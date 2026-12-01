// vdisplay: gives a Mac a screen whose shape can change, for FoldDesk.
//
// A Mac without a monitor gets a stand-in screen with one size (1920 x 1080).
// This helper replaces it with a virtual screen of the same size, and resizes
// that screen when FoldDesk on the phone asks, so the Mac's desktop has exactly
// the shape of the space the phone has for it: no black bars.
//
// The phone asks over plain HTTP on port 21120. There is no password, so the
// helper only answers Tailscale addresses (100.64.0.0/10) and the Mac itself.
// Change allowed() below if your private network uses another range. Do not
// open this port to the internet.
//   GET /size?w=1200&h=900   make the screen this size (also "I am still here")
//   GET /home                back to 1920 x 1080
//   GET /                    the current size
// The phone repeats /size every 30 seconds. After 90 seconds without one the
// screen goes back to 1920 x 1080 by itself.
//
// CGVirtualDisplay is a private Apple API (other virtual display tools use it
// too) and may break with a macOS update. The screen exists for as long as
// this process runs; when it stops, macOS brings its stand-in screen back.
// On a Mac with a real monitor the virtual screen is added as a second one.
//
//   vdisplay            run until stopped (the launchd job)
//   vdisplay --probe N  make the screen, print what macOS sees, exit after N seconds

#import <Cocoa/Cocoa.h>
#import <CoreGraphics/CoreGraphics.h>

@interface CGVirtualDisplayMode : NSObject
@property(readonly, nonatomic) NSUInteger width;
@property(readonly, nonatomic) NSUInteger height;
@property(readonly, nonatomic) double refreshRate;
- (instancetype)initWithWidth:(NSUInteger)width height:(NSUInteger)height refreshRate:(double)refreshRate;
@end

@interface CGVirtualDisplaySettings : NSObject
@property(retain, nonatomic) NSArray<CGVirtualDisplayMode *> *modes;
@property(nonatomic) unsigned int hiDPI;
@end

@interface CGVirtualDisplayDescriptor : NSObject
@property(retain, nonatomic) dispatch_queue_t queue;
@property(retain, nonatomic) NSString *name;
@property(nonatomic) unsigned int maxPixelsWide;
@property(nonatomic) unsigned int maxPixelsHigh;
@property(nonatomic) CGSize sizeInMillimeters;
@property(nonatomic) unsigned int vendorID;
@property(nonatomic) unsigned int productID;
@property(nonatomic) unsigned int serialNum;
@property(copy, nonatomic) void (^terminationHandler)(id, id);
@end

@interface CGVirtualDisplay : NSObject
@property(readonly, nonatomic) CGDirectDisplayID displayID;
- (instancetype)initWithDescriptor:(CGVirtualDisplayDescriptor *)descriptor;
- (BOOL)applySettings:(CGVirtualDisplaySettings *)settings;
@end

#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>

static const int kHomeW = 1920, kHomeH = 1080;
static const int kPort = 21120;
static const double kQuietSeconds = 90;

static CGVirtualDisplay *gDisplay;
static int gW = 0, gH = 0;
static NSDate *gLastAsked;

// The first size in the list is the screen's own size: macOS switches to it.
static BOOL resize(int w, int h) {
    if (w == gW && h == gH) return YES;
    CGVirtualDisplaySettings *settings = [[CGVirtualDisplaySettings alloc] init];
    settings.hiDPI = 0;
    settings.modes = @[[[CGVirtualDisplayMode alloc] initWithWidth:w height:h refreshRate:60]];
    if (![gDisplay applySettings:settings]) return NO;
    gW = w; gH = h;
    NSLog(@"screen is now %d x %d", w, h);
    return YES;
}

static int number(NSString *query, NSString *key) {
    for (NSString *part in [query componentsSeparatedByString:@"&"]) {
        NSArray *kv = [part componentsSeparatedByString:@"="];
        if (kv.count == 2 && [kv[0] isEqualToString:key]) return [kv[1] intValue];
    }
    return 0;
}

static NSString *answer(NSString *request) {
    NSArray *words = [request componentsSeparatedByString:@" "];
    if (words.count < 2 || ![words[0] isEqualToString:@"GET"]) return nil;
    NSString *path = words[1], *query = @"";
    NSRange q = [path rangeOfString:@"?"];
    if (q.location != NSNotFound) { query = [path substringFromIndex:q.location + 1]; path = [path substringToIndex:q.location]; }
    if ([path isEqualToString:@"/size"]) {
        int w = number(query, @"w") / 2 * 2, h = number(query, @"h") / 2 * 2;
        if (w < 800 || w > 2560 || h < 600 || h > 1600) return nil;
        gLastAsked = [NSDate date];
        if (!resize(w, h)) return nil;
    } else if ([path isEqualToString:@"/home"]) {
        if (!resize(kHomeW, kHomeH)) return nil;
    } else if (![path isEqualToString:@"/"]) {
        return nil;
    }
    return [NSString stringWithFormat:@"%dx%d\n", gW, gH];
}

// Tailscale (100.64.0.0/10) and this Mac itself only.
static BOOL allowed(struct sockaddr_in *peer) {
    uint32_t ip = ntohl(peer->sin_addr.s_addr);
    return (ip >> 22) == (0x64400000u >> 22) || (ip >> 24) == 127;
}

static void serve(void) {
    int fd = socket(AF_INET, SOCK_STREAM, 0), yes = 1;
    setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);
    struct sockaddr_in addr = {.sin_len = sizeof addr, .sin_family = AF_INET, .sin_port = htons(kPort), .sin_addr.s_addr = INADDR_ANY};
    if (bind(fd, (struct sockaddr *)&addr, sizeof addr) || listen(fd, 8)) {
        NSLog(@"cannot listen on port %d: %s", kPort, strerror(errno));
        exit(1);
    }
    dispatch_source_t src = dispatch_source_create(DISPATCH_SOURCE_TYPE_READ, fd, 0, dispatch_get_main_queue());
    dispatch_source_set_event_handler(src, ^{
        struct sockaddr_in peer; socklen_t len = sizeof peer;
        int c = accept(fd, (struct sockaddr *)&peer, &len);
        if (c < 0) return;
        struct timeval tv = {.tv_sec = 2};
        setsockopt(c, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof tv);
        char buf[1024]; ssize_t n = allowed(&peer) ? recv(c, buf, sizeof buf - 1, 0) : 0;
        NSString *body = nil;
        if (n > 0) {
            buf[n] = 0;
            NSString *line = [[@(buf) componentsSeparatedByString:@"\r\n"] firstObject];
            body = line ? answer(line) : nil;
        }
        NSString *reply = body
            ? [NSString stringWithFormat:@"HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: %lu\r\nConnection: close\r\n\r\n%@", (unsigned long)body.length, body]
            : @"HTTP/1.1 400 Bad Request\r\nContent-Length: 0\r\nConnection: close\r\n\r\n";
        send(c, reply.UTF8String, strlen(reply.UTF8String), 0);
        close(c);
    });
    dispatch_resume(src);
    static dispatch_source_t listener;
    listener = src;
    (void)listener;

    // The phone went away without saying so: put the Mac's own size back.
    static dispatch_source_t timer;
    timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(timer, dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC), 15 * NSEC_PER_SEC, NSEC_PER_SEC);
    dispatch_source_set_event_handler(timer, ^{
        if ((gW != kHomeW || gH != kHomeH) && -[gLastAsked timeIntervalSinceNow] > kQuietSeconds) resize(kHomeW, kHomeH);
    });
    dispatch_resume(timer);
}

static void report(CGDirectDisplayID mine) {
    CGDirectDisplayID ids[16]; uint32_t n = 0;
    CGGetOnlineDisplayList(16, ids, &n);
    for (uint32_t i = 0; i < n; i++) {
        CGDirectDisplayID d = ids[i];
        CFArrayRef all = CGDisplayCopyAllDisplayModes(d, NULL);
        printf("display %u%s: %zux%zu main=%d mirrorOf=%u modes=%ld vendor=%u\n", d, d == mine ? " (ours)" : "",
               CGDisplayPixelsWide(d), CGDisplayPixelsHigh(d), CGDisplayIsMain(d), CGDisplayMirrorsDisplay(d),
               all ? CFArrayGetCount(all) : 0, CGDisplayVendorNumber(d));
        if (all) CFRelease(all);
    }
    fflush(stdout);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        int probe = (argc > 2 && !strcmp(argv[1], "--probe")) ? atoi(argv[2]) : 0;
        if (probe) { printf("before:\n"); report(0); }

        CGVirtualDisplayDescriptor *desc = [[CGVirtualDisplayDescriptor alloc] init];
        desc.queue = dispatch_get_main_queue();
        desc.name = @"RustDesk Fold screen";
        desc.maxPixelsWide = 2560;
        desc.maxPixelsHigh = 1600;
        desc.sizeInMillimeters = CGSizeMake(530, 300);
        desc.vendorID = 0x7E44;      // made up; macOS remembers the screen by these three
        desc.productID = 0xF01D;
        desc.serialNum = 1;
        gDisplay = [[CGVirtualDisplay alloc] initWithDescriptor:desc];
        if (!gDisplay) { NSLog(@"macOS refused to make the screen"); return 1; }
        // Start at the size the Mac had, so nothing moves until the phone asks.
        if (!resize(kHomeW, kHomeH)) { NSLog(@"macOS refused the size"); return 1; }
        serve();
        if (probe) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, probe * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                report(gDisplay.displayID);
                exit(0);
            });
        }
        [[NSRunLoop mainRunLoop] run];
    }
    return 0;
}
