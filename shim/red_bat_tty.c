/* Terminal probes for red-bat: stdout TTY, columns and rows via ioctl. */
#ifndef _WIN32
#define _POSIX_C_SOURCE 200809L
#endif
#ifdef _WIN32
#include <io.h>
#include <stddef.h>
#include <stdio.h>
#define popen _popen
#define pclose _pclose
#include <windows.h>
int red_bat_stdout_is_tty(void) { return _isatty(1); }
int red_bat_terminal_width(void) {
    HANDLE h = GetStdHandle(STD_OUTPUT_HANDLE);
    CONSOLE_SCREEN_BUFFER_INFO info;
    if (h != INVALID_HANDLE_VALUE && GetConsoleScreenBufferInfo(h, &info)) {
        return (int)(info.srWindow.Right - info.srWindow.Left + 1);
    }
    return 0;
}
int red_bat_terminal_height(void) {
    HANDLE h = GetStdHandle(STD_OUTPUT_HANDLE);
    CONSOLE_SCREEN_BUFFER_INFO info;
    if (h != INVALID_HANDLE_VALUE && GetConsoleScreenBufferInfo(h, &info)) {
        return (int)(info.srWindow.Bottom - info.srWindow.Top + 1);
    }
    return 0;
}
#else
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/ioctl.h>
#include <unistd.h>
int red_bat_stdout_is_tty(void) { return isatty(1); }
int red_bat_terminal_width(void) {
    struct winsize ws;
    if (ioctl(1, TIOCGWINSZ, &ws) == 0 && ws.ws_col > 0) return (int)ws.ws_col;
    return 0;
}
int red_bat_terminal_height(void) {
    struct winsize ws;
    if (ioctl(1, TIOCGWINSZ, &ws) == 0 && ws.ws_row > 0) return (int)ws.ws_row;
    return 0;
}
#endif

int red_bat_run_pager(const char *cmd, const unsigned char *data, size_t len) {
    if (!cmd || !*cmd) return -1;
#ifndef _WIN32
    setenv("LESSCHARSET", "UTF-8", 1);
#endif
    FILE *fp = popen(cmd, "w");
    if (!fp) return -1;
    if (len > 0 && data) fwrite(data, 1, len, fp);
    return pclose(fp);
}
