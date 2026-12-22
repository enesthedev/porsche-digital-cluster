// LD_PRELOAD shim for Porsche UI: plays every sound the driver hears (turn signal, warning chimes) on its own
// playback thread. Porsche UI's own sounds never reach the card: it ticked on its own while driving, and it
// opened the card only now and then, so sounds mixed into its stream came out uneven or not at all.
// Triggers: QML writes "1"/"0" to /dev/shm/turn on every lamp change ("1" = tick, "0" = tock) and the chime state
// to /dev/shm/chime ("1" = repeat warn.raw every WARN_PERIOD frames, "2" = gong once, "3" = repeat door.raw).
// While a chime sounds the tick is ducked to DUCK_GAIN; a soft knee replaces hard clipping.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define TICK_GAIN 0.9f   // tick level when nothing else plays
#define DUCK_GAIN 0.25f  // tick level under a chime (~ -12 dB)
#define WARN_GAIN 0.8f
#define WARN_PERIOD 44100

#define RATE 44100
#define CH 256        // frames per write = period, 5.8 ms (fallback 1024 if the codec refuses 256)
#define NPER 4        // real buffer 1024 frames = 23 ms
#define LAT_US 50000  // lamp edge -> click enters the stream; audible ~17 ms later. Calibration knob
#define LATE_US 150000 // a click that could not start within this is dropped, never bunched up
#define IDLE_US 3000000 // close the device after this much silence
#define WIN_US 30000  // an edge this close to the predicted beat is smoothed, else resync
#define SMOOTH 0.3f   // 1 = follow every edge exactly; lower = steadier beat

struct pcm; struct pcm_params;
struct pcm_config { unsigned channels, rate, period_size, period_count; int format;
                    unsigned start_threshold, stop_threshold, silence_threshold, pad[8]; };

static short *snd[5]; static int snd_len[5];   // 0 tick, 1 tock, 2 warn, 3 gong, 4 door
static int cur = -1, pos, wcur = -1, wpos, wsince, due_snd;
static char last, wlast;
static float gain = TICK_GAIN;
static long long due, prev_due, period = 420000;

static long long now_us(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1000000LL + t.tv_nsec / 1000; }

static void load(int i, const char *path) {
    int fd = open(path, O_RDONLY); if (fd < 0) return;
    off_t n = lseek(fd, 0, SEEK_END); lseek(fd, 0, SEEK_SET);
    snd[i] = malloc(n); snd_len[i] = read(fd, snd[i], n) / 2; close(fd);
}

static void poll_trigger(void) {
    char c = 0; int fd = open("/dev/shm/turn", O_RDONLY);
    if (fd >= 0) {
        if (read(fd, &c, 1) == 1 && c != last) {          // empty read (file mid-rewrite): keep state, next poll gets it
            char was = last; last = c;
            if (was) {                                    // first read only syncs state
                long long t = now_us() + LAT_US, d = t - (prev_due + period);
                if (prev_due && d > -WIN_US && d < WIN_US) { period += (t - prev_due - period) / 8; t -= (long long)(d * (1 - SMOOTH)); }
                prev_due = due = t; due_snd = c != '1';
            }
        }
        close(fd);
    }
    fd = open("/dev/shm/chime", O_RDONLY); c = 0;
    if (fd < 0) { wlast = '0'; return; }
    if (read(fd, &c, 1) == 1 && c != wlast) {
        if (c == '2' && wlast) { wcur = 3; wpos = 0; }    // a stale "2" at start-up does not gong
        if (c == '1' || c == '3') wsince = WARN_PERIOD;
        wlast = c;
    }
    close(fd);
}

// soft knee above 0.75 FS: smooth instead of hard clipping
static short limit(float v) {
    const float k = 24576.f, r = 32767.f - k;
    float a = v < 0 ? -v : v;
    if (a > k) a = k + r * (a - k) / (a - k + r);
    return (short)(v < 0 ? -a : a);
}

static void *player(void *arg) {
    struct pcm *(*r_open)(unsigned, unsigned, unsigned, struct pcm_config *) = dlsym(RTLD_NEXT, "pcm_open");
    int (*r_close)(struct pcm *) = dlsym(RTLD_NEXT, "pcm_close");
    int (*r_ready)(struct pcm *) = dlsym(RTLD_NEXT, "pcm_is_ready");
    int (*r_fd)(struct pcm *) = dlsym(RTLD_NEXT, "pcm_get_poll_fd");
    int (*r_write)(struct pcm *, const void *, unsigned) = dlsym(RTLD_NEXT, "pcm_write");
    load(0, "/usr/res/audio/tick.raw"); load(1, "/usr/res/audio/tock.raw"); load(2, "/usr/res/audio/warn.raw");
    load(3, "/usr/res/audio/gong.raw"); load(4, "/usr/res/audio/door.raw");
    struct sched_param sp = { .sched_priority = 10 }; pthread_setschedparam(pthread_self(), SCHED_FIFO, &sp);
    struct pcm *p = 0; long long busy_until = 0, active = 0; short buf[CH];
    for (;;) {
        poll_trigger();
        long long now = now_us();
        if (due && now - due > LATE_US) due = 0;
        if (cur >= 0 && !snd[cur]) cur = -1;
        if (wcur >= 0 && !snd[wcur]) wcur = -1;
        int rep = wlast == '1' || wlast == '3';
        int want = due || cur >= 0 || wcur >= 0 || rep;
        if (!p) {
            if (!want || now < busy_until) { usleep(5000); continue; }
            int fd = open("/dev/snd/pcmC0D0p", O_WRONLY | O_NONBLOCK);   // probe, so a busy card never blocks us
            if (fd < 0) { busy_until = now + 100000; continue; }
            close(fd);
            struct pcm_config c = { 1, RATE, CH, NPER, 0, CH, CH * NPER };
            p = r_open(0, 0, 0, &c);
            if (!p || !r_ready(p)) {                      // codec refuses short periods: same data, longer buffer
                if (p) r_close(p);
                c.period_size = 1024; c.start_threshold = 1024; c.stop_threshold = 1024 * NPER; p = r_open(0, 0, 0, &c);
            }
            if (!p || !r_ready(p)) { if (p) r_close(p); p = 0; busy_until = now + 100000; continue; }
            fcntl(r_fd(p), F_SETFD, FD_CLOEXEC);          // children must not inherit the card (the vendor does the same)
            memset(buf, 0, sizeof buf);
            for (int i = 0; i < NPER; i++) r_write(p, buf, sizeof buf);   // prefill: from here latency is constant
            active = now_us();
            static int logged; if (!logged++) fprintf(stderr, "turnmix: card open, period %u, %lld ms\n", c.period_size, (active - now) / 1000);
            now = active;
        }
        long off = due ? (long)((due - now) * RATE / 1000000) : CH; if (off < 0) off = 0;
        if (rep && wcur < 0 && (wsince += CH) >= WARN_PERIOD) { wcur = wlast == '1' ? 2 : 4; wpos = 0; wsince = 0; if (!snd[wcur]) wcur = -1; }
        float target = wcur >= 0 ? DUCK_GAIN : TICK_GAIN;
        for (int i = 0; i < CH; i++) {
            if (i == off) { cur = snd[due_snd] ? due_snd : -1; pos = 0; due = 0; }   // sample-accurate click start
            gain += (target - gain) * 0.002f;
            float v = 0;
            if (cur >= 0) { v += snd[cur][pos] * gain; if (++pos >= snd_len[cur]) cur = -1; }
            if (wcur >= 0) { v += snd[wcur][wpos] * WARN_GAIN; if (++wpos >= snd_len[wcur]) wcur = -1; }
            buf[i] = limit(v);
        }
        if (want) active = now;
        if (r_write(p, buf, sizeof buf) || now - active > IDLE_US) { r_close(p); p = 0; }   // xrun / error: reopen on demand
    }
    return 0;
}

// ---- the vendor only ever gets a stand-in: it never reaches the card ----
static int ours(void) { static int v = -1; if (v < 0) v = !strcmp(program_invocation_short_name, "PorscheUI"); return v; }
#define PASS(name, type, args, call) if (!ours()) { static type (*real) args; if (!real) real = dlsym(RTLD_NEXT, name); return real call; }
static struct { unsigned ch, rate; } fake = { 1, RATE };
struct pcm *pcm_open(unsigned card, unsigned dev, unsigned flags, struct pcm_config *c) {
    PASS("pcm_open", struct pcm *, (unsigned, unsigned, unsigned, struct pcm_config *), (card, dev, flags, c))
   
    if (c && c->channels) fake.ch = c->channels;
    if (c && c->rate) fake.rate = c->rate;
    return (struct pcm *)&fake;
}
int pcm_close(struct pcm *p) {
    PASS("pcm_close", int, (struct pcm *), (p))
    return 0; }
int pcm_is_ready(struct pcm *p) {
    PASS("pcm_is_ready", int, (struct pcm *), (p))
    return 1; }
int pcm_start(struct pcm *p) {
    PASS("pcm_start", int, (struct pcm *), (p))
    return 0; }
const char *pcm_get_error(struct pcm *p) {
    PASS("pcm_get_error", const char *, (struct pcm *), (p))
    return ""; }
unsigned pcm_get_buffer_size(struct pcm *p) {
    PASS("pcm_get_buffer_size", unsigned, (struct pcm *), (p))
    return 1024; }
unsigned pcm_frames_to_bytes(struct pcm *p, unsigned f) {
    PASS("pcm_frames_to_bytes", unsigned, (struct pcm *, unsigned), (p, f))
    return f * fake.ch * 2; }
int pcm_get_poll_fd(struct pcm *p) {
    PASS("pcm_get_poll_fd", int, (struct pcm *), (p))
    return -1; }                 // vendor only does fcntl(F_SETFD) on it
struct pcm_params *pcm_params_get(unsigned card, unsigned dev, unsigned flags) {
    PASS("pcm_params_get", struct pcm_params *, (unsigned, unsigned, unsigned), (card, dev, flags))
    return (struct pcm_params *)&fake; }
void pcm_params_free(struct pcm_params *p) {
    if (!ours()) { void (*real)(struct pcm_params *) = dlsym(RTLD_NEXT, "pcm_params_free"); real(p); }
}
unsigned pcm_params_get_min(struct pcm_params *p, int param) {
    PASS("pcm_params_get_min", unsigned, (struct pcm_params *, int), (p, param))
    return 0; }
unsigned pcm_params_get_max(struct pcm_params *p, int param) {
    PASS("pcm_params_get_max", unsigned, (struct pcm_params *, int), (p, param))
    return UINT_MAX; }
int pcm_write(struct pcm *p, const void *d, unsigned n) {
    PASS("pcm_write", int, (struct pcm *, const void *, unsigned), (p, d, n))
            // discard, but take as long as the card would
    usleep((useconds_t)(n / (fake.ch * 2) * 1000000ULL / fake.rate)); return 0;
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
        static int started; if (!started && ours()) { started = 1; pthread_t t; pthread_create(&t, 0, player, 0); }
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
// (that is the moment it is exact) and we are >= 2 s off, set the system clock to it.
// The first frame is applied at once (its seconds may be ~12 s stale; the next change makes it exact). Porsche UI itself
// calls stime() every minute with the seconds cut off, which put the clock a minute back: ignored once we are in sync.
#include <stdio.h>
#include <time.h>
#include <sys/time.h>
static unsigned char ck[11]; static int ck_n; static int ck_last_s = -1, ck_synced;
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
    struct tm t = {0}; t.tm_year = Y - 1900; t.tm_mon = M - 1; t.tm_mday = D; t.tm_hour = h; t.tm_min = m; t.tm_sec = s;
    time_t car = timegm(&t), now = time(0);
    int tol = first ? 15 : 1;
    if (car > now + tol || car < now - tol) { struct timeval tv = { car, 0 }; settimeofday(&tv, 0); }
    ck_synced = 1;
}
int stime(const time_t *t) {
    if (ck_synced) return 0;
    struct timeval tv = { *t, 0 }; return settimeofday(&tv, 0);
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
