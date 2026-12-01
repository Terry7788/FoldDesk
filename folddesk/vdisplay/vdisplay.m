// vdisplay: gives a Mac a screen whose shape can change, for FoldDesk.
//
// A Mac's screen is rarely the shape of the space a phone has for it. This
// helper makes a virtual screen and resizes it when FoldDesk on the phone
// asks, so the Mac's desktop has exactly that shape: no black bars. On a Mac
// without a monitor the virtual screen replaces the 1920 x 1080 stand-in that
// macOS provides; on a Mac with a monitor it is added as a second screen.
//
// The phone asks over plain HTTP on port 21120:
//   GET /size?w=1200&h=900&k=KEY   make the screen this size (also "I am still here")
//   GET /home?k=KEY                back to 1920 x 1080
//   GET /?k=KEY                    the current size
// The phone repeats /size every 30 seconds. After 90 seconds without one the
// screen goes back to 1920 x 1080 by itself.
//
// Security (see SECURITY.md in the repository):
//   - Clients must be on a private network (allowed() below). Others are dropped.
//   - Every request needs the key from the key file. Five wrong keys in a row
//     lock key checking for a minute.
//   - Requests are not encrypted. Never forward this port from the internet.
//   - All it can do is resize its own virtual screen.
//
// CGVirtualDisplay is a private Apple API and may break with a macOS update.
// The screen exists for as long as this process runs.
//
//   vdisplay --key-file PATH   run until stopped (the launchd job)

#import <Cocoa/Cocoa.h>
#import <CoreGraphics/CoreGraphics.h>
#include <arpa/inet.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <signal.h>
#include <sys/socket.h>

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

static const int kHomeW = 1920, kHomeH = 1080;
#ifndef VDISPLAY_PORT
#define VDISPLAY_PORT 21120
#endif
static const int kPort = VDISPLAY_PORT;
static const double kQuietSeconds = 90;
static const int kMaxBadKeys = 5;
static const double kLockSeconds = 60;

// Everything below runs on the main queue unless it says otherwise.
static CGVirtualDisplay *gDisplay;
static int gW = 0, gH = 0;
static NSDate *gLastAsked;
static NSString *gKey;
static int gBadKeys = 0;
static NSDate *gLockedUntil;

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

static NSString *param(NSString *query, NSString *name) {
    for (NSString *part in [query componentsSeparatedByString:@"&"]) {
        NSRange eq = [part rangeOfString:@"="];
        if (eq.location != NSNotFound && [[part substringToIndex:eq.location] isEqualToString:name]) {
            return [part substringFromIndex:eq.location + 1];
        }
    }
    return @"";
}

// Compares every byte whatever the input, so the time taken says nothing
// about how much of a guess was right.
static BOOL keyMatches(NSString *given) {
    if (gLockedUntil && [gLockedUntil timeIntervalSinceNow] > 0) return NO;
    NSData *a = [gKey dataUsingEncoding:NSUTF8StringEncoding];
    NSData *b = [given dataUsingEncoding:NSUTF8StringEncoding];
    const unsigned char *pa = a.bytes, *pb = b.bytes;
    unsigned char diff = (unsigned char)(a.length != b.length);
    for (NSUInteger i = 0; i < a.length; i++) diff |= pa[i] ^ (i < b.length ? pb[i] : 0);
    if (diff == 0) { gBadKeys = 0; return YES; }
    if (++gBadKeys >= kMaxBadKeys) {
        gBadKeys = 0;
        gLockedUntil = [NSDate dateWithTimeIntervalSinceNow:kLockSeconds];
        NSLog(@"%d wrong keys: ignoring keys for %.0f seconds", kMaxBadKeys, kLockSeconds);
    }
    return NO;
}

// The HTTP status for a request line, and the body for a 200.
static int answer(NSString *request, NSString **body) {
    NSArray<NSString *> *words = [request componentsSeparatedByString:@" "];
    if (words.count < 2 || ![words[0] isEqualToString:@"GET"]) return 400;
    NSString *path = words[1], *query = @"";
    NSRange q = [path rangeOfString:@"?"];
    if (q.location != NSNotFound) {
        query = [path substringFromIndex:q.location + 1];
        path = [path substringToIndex:q.location];
    }
    BOOL size = [path isEqualToString:@"/size"], home = [path isEqualToString:@"/home"];
    if (!size && !home && ![path isEqualToString:@"/"]) return 400;
    if (!keyMatches(param(query, @"k"))) return 403;
    if (size) {
        int w = [param(query, @"w") intValue] / 2 * 2, h = [param(query, @"h") intValue] / 2 * 2;
        if (w < 800 || w > 2560 || h < 600 || h > 1600) return 400;
        gLastAsked = [NSDate date];
        if (!resize(w, h)) return 400;
    } else if (home) {
        if (!resize(kHomeW, kHomeH)) return 400;
    }
    *body = [NSString stringWithFormat:@"%dx%d\n", gW, gH];
    return 200;
}

// Private networks only: this Mac, home and office ranges, link-local, and
// 100.64.0.0/10, which Tailscale uses. Anything else is the internet.
static BOOL allowed(const struct sockaddr_in *peer) {
    uint32_t ip = ntohl(peer->sin_addr.s_addr);
    return (ip >> 24) == 127                      // 127.0.0.0/8
        || (ip >> 24) == 10                       // 10.0.0.0/8
        || (ip >> 20) == ((172u << 4) | 1)        // 172.16.0.0/12
        || (ip >> 16) == ((192u << 8) | 168)      // 192.168.0.0/16
        || (ip >> 16) == ((169u << 8) | 254)      // 169.254.0.0/16
        || (ip >> 22) == ((100u << 2) | 1);       // 100.64.0.0/10
}

// One client, on a background queue so a slow one cannot hold up the screen.
static void serveClient(int c) {
    struct timeval tv = {.tv_sec = 2};
    int yes = 1;
    // An accepted socket inherits the listener's non-blocking mode on macOS.
    fcntl(c, F_SETFL, fcntl(c, F_GETFL) & ~O_NONBLOCK);
    setsockopt(c, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof tv);
    setsockopt(c, SOL_SOCKET, SO_SNDTIMEO, &tv, sizeof tv);
    setsockopt(c, SOL_SOCKET, SO_NOSIGPIPE, &yes, sizeof yes);
    char buf[1024];
    ssize_t n = recv(c, buf, sizeof buf - 1, 0);
    __block int status = 400;
    __block NSString *body = nil;
    if (n > 0) {
        buf[n] = 0;
        NSString *line = [[@(buf) componentsSeparatedByString:@"\r\n"] firstObject];
        if (line) dispatch_sync(dispatch_get_main_queue(), ^{ status = answer(line, &body); });
    }
    NSString *text = status == 200 ? @"OK" : status == 403 ? @"Forbidden" : @"Bad Request";
    NSString *reply = [NSString stringWithFormat:
        @"HTTP/1.1 %d %@\r\nContent-Type: text/plain\r\nContent-Length: %lu\r\nConnection: close\r\n\r\n%@",
        status, text, (unsigned long)body.length, body ?: @""];
    send(c, reply.UTF8String, strlen(reply.UTF8String), 0);
    close(c);
}

// Returns the listening socket, or -1.
static int listenSocket(void) {
    int fd = socket(AF_INET, SOCK_STREAM, 0), yes = 1;
    if (fd < 0) return -1;
    setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);
    struct sockaddr_in addr = {.sin_len = sizeof addr, .sin_family = AF_INET, .sin_port = htons(kPort),
                               .sin_addr.s_addr = htonl(INADDR_ANY)};
    if (bind(fd, (struct sockaddr *)&addr, sizeof addr) || listen(fd, 8) || fcntl(fd, F_SETFL, O_NONBLOCK)) {
        close(fd);
        return -1;
    }
    return fd;
}

static void serve(int fd) {
    static dispatch_source_t listener, timer;
    listener = dispatch_source_create(DISPATCH_SOURCE_TYPE_READ, fd, 0, dispatch_get_main_queue());
    dispatch_source_set_event_handler(listener, ^{
        for (;;) {
            struct sockaddr_in peer;
            socklen_t len = sizeof peer;
            int c = accept(fd, (struct sockaddr *)&peer, &len);
            if (c < 0) break;
            // Not from a private network: hang up without a word.
            if (!allowed(&peer)) { close(c); continue; }
            dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ serveClient(c); });
        }
    });
    dispatch_resume(listener);

    // The phone went away without saying so: put the Mac's own size back.
    timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(timer, dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC), 15 * NSEC_PER_SEC, NSEC_PER_SEC);
    dispatch_source_set_event_handler(timer, ^{
        if ((gW != kHomeW || gH != kHomeH) && -[gLastAsked timeIntervalSinceNow] > kQuietSeconds) resize(kHomeW, kHomeH);
    });
    dispatch_resume(timer);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        signal(SIGPIPE, SIG_IGN);
        if (argc != 3 || strcmp(argv[1], "--key-file")) {
            fprintf(stderr, "usage: vdisplay --key-file PATH\n");
            return 2;
        }
        NSString *key = [NSString stringWithContentsOfFile:@(argv[2]) encoding:NSUTF8StringEncoding error:nil];
        gKey = [key stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        if (gKey.length < 8) { NSLog(@"the key file is missing or its key is shorter than 8 characters"); return 2; }

        // The port first: if it is taken, stop before touching the screen.
        int fd = listenSocket();
        if (fd < 0) { NSLog(@"cannot listen on port %d: %s", kPort, strerror(errno)); return 1; }

        CGVirtualDisplayDescriptor *desc = [[CGVirtualDisplayDescriptor alloc] init];
        desc.queue = dispatch_get_main_queue();
        desc.name = @"FoldDesk screen";
        desc.maxPixelsWide = 2560;
        desc.maxPixelsHigh = 1600;
        desc.sizeInMillimeters = CGSizeMake(530, 300);
        desc.vendorID = 0x7E44;      // made up; macOS remembers the screen by these three
        desc.productID = 0xF01D;
        desc.serialNum = 1;
        gDisplay = [[CGVirtualDisplay alloc] initWithDescriptor:desc];
        if (!gDisplay) { NSLog(@"macOS refused to make the screen"); return 1; }
        // Start at the usual size, so nothing moves until the phone asks.
        if (!resize(kHomeW, kHomeH)) { NSLog(@"macOS refused the size"); return 1; }
        serve(fd);
        [[NSRunLoop mainRunLoop] run];
    }
    return 0;
}
