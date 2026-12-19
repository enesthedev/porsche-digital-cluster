// LD_PRELOAD shim for Porsche UI: mixes a turn-signal tick/tock into Porsche UI's own
// tinyalsa stream (Porsche UI keeps pcmC0D0p open and RUNNING, so nobody else can play).
// Trigger: QML writes "1"/"0" to /dev/shm/turn on every indicator change;
// a change to "1" plays tick, to "0" plays tock.
//
// Arbitration (OEM-style priority, cf. ISO/TR 12204): Porsche UI's warning chimes win.
// While a chime is sounding, the tick is ducked to DUCK_GAIN instead of summing
// at full level; a soft knee replaces hard clipping so overlaps never distort.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <fcntl.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/stat.h>
#include <time.h>

#define TICK_GAIN 0.9f   // tick level when nothing else plays
#define DUCK_GAIN 0.25f  // tick level under a chime (~ -12 dB)
#define CHIME_THR 600.f  // envelope level that counts as "chime playing" (~ -35 dBFS)

struct pcm;
struct pcm_config { unsigned int channels, rate; }; // leading fields only

static short *snd[5]; static int snd_len[5];   // 0 tick, 1 tock, 2 warn, 3 gong, 4 door
static int cur = -1, pos;
static unsigned int chans = 1;
static char last = 0;
static int tick;
static float env, gain = TICK_GAIN;
// warning voice: /dev/shm/chime "1" = repeat warn.raw every WARN_PERIOD frames, "2" = gong once, "3" = repeat door.raw
#define WARN_GAIN 0.8f
#define WARN_PERIOD 44100
static char wlast = 0; static int wcur = -1, wpos, wsince;
// door tick: Porsche UI plays its turn tick while a door is open at a standstill (it loads NS06/07 once, so the
// file can't be swapped). The UI writes /dev/shm/doorquiet "1" then; unless the flasher is working
// (/dev/shm/turn written < 2 s ago) the UI's own output is muted and only our mix plays.
static int mute;

static void load(int i, const char *path) {
    int fd = open(path, O_RDONLY); if (fd < 0) return;
    off_t n = lseek(fd, 0, SEEK_END); lseek(fd, 0, SEEK_SET);
    snd[i] = malloc(n); snd_len[i] = read(fd, snd[i], n) / 2; close(fd);
}

static void poll_trigger(void) {
    char c = 0; int fd = open("/dev/shm/turn", O_RDONLY);
    if (fd >= 0) {
        if (read(fd, &c, 1) == 1 && c != last) {
            char was = last; last = c;
            if (was) { cur = (c == '1') ? 0 : 1; pos = 0; }   // first read only syncs state
        }
        close(fd);
    }
    fd = open("/dev/shm/chime", O_RDONLY); c = 0;
    if (fd < 0) { wlast = '0'; return; }
    if (read(fd, &c, 1) == 1 && c != wlast) {
        if (c == '2') { wcur = 3; wpos = 0; }
        if (c == '1' || c == '3') wsince = WARN_PERIOD;      // start the repeat immediately
        wlast = c;
    }
    close(fd);
    fd = open("/dev/shm/doorquiet", O_RDONLY); c = 0;
    if (fd >= 0) { if (read(fd, &c, 1) != 1) c = 0; close(fd); }
    struct stat st; struct timespec now; clock_gettime(CLOCK_REALTIME, &now);
    mute = c == '1' && !(stat("/dev/shm/turn", &st) == 0 && now.tv_sec - st.st_mtime < 2);
}

// soft knee above 0.75 FS: smooth instead of hard clipping
static short limit(float v) {
    const float k = 24576.f, r = 32767.f - k;
    float a = v < 0 ? -v : v;
    if (a > k) a = k + r * (a - k) / (a - k + r);
    return (short)(v < 0 ? -a : a);
}

struct pcm *pcm_open(unsigned int card, unsigned int dev, unsigned int flags, struct pcm_config *cfg) {
    static struct pcm *(*real)(unsigned int, unsigned int, unsigned int, struct pcm_config *);
    if (!real) real = dlsym(RTLD_NEXT, "pcm_open");
    if (cfg && cfg->channels) chans = cfg->channels;
    if (!snd[0]) { load(0, "/usr/res/audio/tick.raw"); load(1, "/usr/res/audio/tock.raw");
                    load(2, "/usr/res/audio/warn.raw"); load(3, "/usr/res/audio/gong.raw");
                    load(4, "/usr/res/audio/door.raw"); }
    return real(card, dev, flags, cfg);
}

int pcm_write(struct pcm *p, const void *data, unsigned int count) {
    static int (*real)(struct pcm *, const void *, unsigned int);
    if (!real) real = dlsym(RTLD_NEXT, "pcm_write");
    if ((++tick & 3) == 0) poll_trigger();  // ponytail: ~10 polls/s at 1024-frame periods
    const short *in = data; int n = count / 2;
    // envelope of Porsche UI's own output: fast attack, ~150 ms release
    for (int i = 0; i < n; i++) {
        float a = in[i] < 0 ? -in[i] : in[i];
        env = a > env ? a : env * 0.9997f;
    }
    if ((wlast == '1' || wlast == '3') && wcur < 0 && (wsince += n / chans) >= WARN_PERIOD) { wcur = wlast == '1' ? 2 : 4; wpos = 0; wsince = 0; }
    if (wcur >= 0 && !snd[wcur]) wcur = -1;
    if ((cur < 0 || !snd[cur]) && wcur < 0 && !mute) return real(p, data, count);
    float target = (env > CHIME_THR || wcur >= 0) ? DUCK_GAIN : TICK_GAIN;
    short *buf = malloc(count);
    for (int i = 0; i < n; i++) {
        gain += (target - gain) * 0.002f;   // ~10 ms glide, no zipper noise
        float v = mute ? 0 : in[i];
        int last_ch = (i % chans) == chans - 1;
        if (cur >= 0 && snd[cur]) {
            v += snd[cur][pos] * gain;
            if (last_ch && ++pos >= snd_len[cur]) cur = -1;
        }
        if (wcur >= 0) {
            v += snd[wcur][wpos] * WARN_GAIN;
            if (last_ch && ++wpos >= snd_len[wcur]) wcur = -1;
        }
        buf[i] = limit(v);
    }
    int r = real(p, buf, count); free(buf); return r;
}

// ---- ttyS2 tap: copies every byte Porsche UI reads from the MCU link into /dev/shm/ttyS2.bin
// (read-only observation, capped at 4 MB) to find out which CAN fields the MCU forwards.
#include <stdarg.h>
#include <string.h>
#include <sys/types.h>
static int mcu_fd = -1, tap_fd = -1; static long tap_n;
static void tap_note(const char *path, int fd) {
    if (fd >= 0 && path && strcmp(path, "/dev/ttyS2") == 0) {
        mcu_fd = fd;
        if (tap_fd < 0) tap_fd = open("/dev/shm/ttyS2.bin", O_WRONLY | O_CREAT | O_TRUNC, 0644);
    }
}
int open(const char *path, int flags, ...) {
    static int (*real)(const char *, int, ...);
    if (!real) real = dlsym(RTLD_NEXT, "open");
    int mode = 0;
    if (flags & O_CREAT) { va_list ap; va_start(ap, flags); mode = va_arg(ap, int); va_end(ap); }
    int fd = real(path, flags, mode); tap_note(path, fd); return fd;
}
int open64(const char *path, int flags, ...) {
    static int (*real)(const char *, int, ...);
    if (!real) real = dlsym(RTLD_NEXT, "open64");
    int mode = 0;
    if (flags & O_CREAT) { va_list ap; va_start(ap, flags); mode = va_arg(ap, int); va_end(ap); }
    int fd = real(path, flags, mode); tap_note(path, fd); return fd;
}
// ---- car clock: the MCU forwards the car's time as 2e 04 07 | 00 YY MM DD hh mm ss | ~sum (UTC on this box).
// The cluster's own clock was left up to a minute behind the climate panel. When the seconds field changes
// (that is the moment it is exact) and we are >= 2 s off, set the system clock to the car's.
#include <stdio.h>
#include <time.h>
#include <sys/time.h>
static unsigned char ck[11]; static int ck_n; static int ck_last_s = -1;
static void clock_byte(unsigned char b) {
    if (ck_n < 11) ck[ck_n++] = b; else { memmove(ck, ck + 1, 10); ck[10] = b; }
    if (ck_n < 11 || ck[0] != 0x2e || ck[1] != 0x04 || ck[2] != 0x07) return;
    unsigned char sum = 0; for (int i = 1; i < 10; i++) sum += ck[i];
    if ((unsigned char)~sum != ck[10]) return;
    int Y = 2000 + ck[4], M = ck[5], D = ck[6], h = ck[7], m = ck[8], s = ck[9];
    ck_n = 0;
    if (M < 1 || M > 12 || D < 1 || D > 31 || h > 23 || m > 59 || s > 59) return;
    if (s == ck_last_s) return;
    int first = ck_last_s < 0; ck_last_s = s;
    if (first) return;                      // first frame: seconds may be stale, wait for an edge
    struct tm t = {0}; t.tm_year = Y - 1900; t.tm_mon = M - 1; t.tm_mday = D; t.tm_hour = h; t.tm_min = m; t.tm_sec = s;
    time_t car = timegm(&t), now = time(0);
    if (car > now + 1 || car < now - 1) { struct timeval tv = { car, 0 }; settimeofday(&tv, 0); }
}
// ---- fuel: type 03 frame (2e 03 20 | 32 bytes | ~sum) carries a µL fuel counter at [0x16..0x17] that wraps
// 0xFFFF -> 0x8000 (15-bit), which the vendor parser rejects as "fuel inc error". Keep our own running total and
// publish "<total_ul> <monotonic_ms>" to /dev/shm/fuel about once a second for the QML trip/instant consumption.
static unsigned char fr[36]; static int fr_n; static int fuel_prev = -1; static unsigned long long fuel_ul; static long fuel_pub;
static void fuel_byte(unsigned char b) {
    if (fr_n < 36) fr[fr_n++] = b; else { memmove(fr, fr + 1, 35); fr[35] = b; }
    if (fr_n < 36 || fr[0] != 0x2e || fr[1] != 0x03 || fr[2] != 0x20) return;
    unsigned char sum = 0; for (int i = 1; i < 35; i++) sum += fr[i];
    if ((unsigned char)~sum != fr[35]) return;
    fr_n = 0;
    int c = fr[3 + 0x16] | fr[3 + 0x17] << 8;
    if (fuel_prev >= 0) { int d = (c - fuel_prev) & 0x7fff; if (d < 3000) fuel_ul += d; }   // >3000 µL/frame = glitch
    fuel_prev = c;
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    long ms = ts.tv_sec * 1000L + ts.tv_nsec / 1000000;
    if (ms - fuel_pub < 1000) return;
    fuel_pub = ms;
    char s[48]; int len = snprintf(s, sizeof s, "%llu %ld\n", fuel_ul, ms);
    int f = open("/dev/shm/fuel.tmp", O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (f >= 0) { write(f, s, len); close(f); rename("/dev/shm/fuel.tmp", "/dev/shm/fuel"); }
}
ssize_t read(int fd, void *buf, size_t n) {
    static ssize_t (*real)(int, void *, size_t);
    if (!real) real = dlsym(RTLD_NEXT, "read");
    ssize_t r = real(fd, buf, n);
    if (fd == mcu_fd && r > 0) for (ssize_t i = 0; i < r; i++) { clock_byte(((unsigned char *)buf)[i]); fuel_byte(((unsigned char *)buf)[i]); }
    if (fd == mcu_fd && r > 0 && tap_fd >= 0 && tap_n < (4L << 20)) { write(tap_fd, buf, r); tap_n += r; }
    return r;
}
// TX side: what Porsche UI sends to the MCU (e.g. on a clock change) -> /dev/shm/ttyS2.tx, capped at 1 MB
static int tx_fd = -1; static long tx_n;
ssize_t write(int fd, const void *buf, size_t n) {
    static ssize_t (*real)(int, const void *, size_t);
    if (!real) real = dlsym(RTLD_NEXT, "write");
    ssize_t r = real(fd, buf, n);
    if (fd == mcu_fd && mcu_fd >= 0 && r > 0 && tx_n < (1L << 20)) {
        if (tx_fd < 0) tx_fd = open("/dev/shm/ttyS2.tx", O_WRONLY | O_CREAT | O_TRUNC, 0644);
        if (tx_fd >= 0) { real(tx_fd, buf, r); tx_n += r; }
    }
    return r;
}
