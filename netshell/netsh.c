// Tiny token-protected command server for the cluster (static aarch64 musl).
// Protocol: client sends "<token>\n<command>\n", then optional stdin bytes.
// The command runs as `sh -c` with the socket as stdin/stdout/stderr.
// ponytail: no TLS, token in plaintext on the LAN; fine on the car's own AP.
#include <fcntl.h>
#include <netinet/in.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

static int readline(int fd, char *buf, int max) {
    int n = 0;
    while (n < max - 1) {
        char ch;
        if (read(fd, &ch, 1) != 1) return -1;
        if (ch == '\n') break;
        buf[n++] = ch;
    }
    buf[n] = 0;
    if (n && buf[n - 1] == '\r') buf[--n] = 0;
    return n;
}

int main(int argc, char **argv) {
    int port = argc > 1 ? atoi(argv[1]) : 2323;
    const char *tokpath = argc > 2 ? argv[2] : "/mnt/UDISK/netsh/token";
    char tok[128];
    int fd = open(tokpath, O_RDONLY);
    if (fd < 0) return 1;
    int n = readline(fd, tok, sizeof tok);
    close(fd);
    if (n < 16) return 1;

    signal(SIGCHLD, SIG_IGN);
    signal(SIGPIPE, SIG_IGN);
    int s = socket(AF_INET, SOCK_STREAM, 0), one = 1;
    setsockopt(s, SOL_SOCKET, SO_REUSEADDR, &one, sizeof one);
    struct sockaddr_in a = {0};
    a.sin_family = AF_INET;
    a.sin_port = htons(port);
    a.sin_addr.s_addr = INADDR_ANY;
    if (bind(s, (void *)&a, sizeof a) || listen(s, 4)) return 1;

    for (;;) {
        int k = accept(s, 0, 0);
        if (k < 0) continue;
        if (fork() == 0) {
            close(s);
            char got[128], cmd[8192];
            alarm(10);
            if (readline(k, got, sizeof got) < 0 || strcmp(got, tok) != 0) {
                sleep(2);
                _exit(1);
            }
            if (readline(k, cmd, sizeof cmd) < 0) _exit(1);
            alarm(0);
            signal(SIGPIPE, SIG_DFL);
            dup2(k, 0); dup2(k, 1); dup2(k, 2);
            if (k > 2) close(k);
            execl("/bin/sh", "sh", "-c", cmd, (char *)0);
            _exit(127);
        }
        close(k);
    }
}
