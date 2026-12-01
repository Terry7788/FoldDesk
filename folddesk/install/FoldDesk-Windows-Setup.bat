@echo off
rem FoldDesk: get this Windows PC ready. Runs folddesk/install/windows.ps1 from the FoldDesk repository.
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk/folddesk/install/windows.ps1 | iex"
pause
