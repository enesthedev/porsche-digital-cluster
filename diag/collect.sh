#!/bin/sh
# Offline diagnosis: waits for the Mac to join the cluster AP, collects black-screen data over Wi-Fi adb, announces when done.
OUT="$(cd "$(dirname "$0")" && pwd)"/$(date +%Y%m%d-%H%M%S)
mkdir -p "$OUT"; LOG="$OUT/run.log"
exec >>"$LOG" 2>&1
echo "start $(date)"
T=192.168.1.1:5555
for i in $(seq 1 180); do   # up to 30 min
  nc -z -G 2 192.168.1.1 5555 2>/dev/null && break
  sleep 10
done
nc -z -G 2 192.168.1.1 5555 || { echo "board never reachable"; say "Cluster not reachable"; exit 1; }
echo "reachable $(date)"; say "Cluster connected, collecting"
adb disconnect $T >/dev/null 2>&1; adb connect $T
A="adb -s $T"
$A shell 'uptime; echo; ps; echo; pidof CarUi; echo; ls -la /mnt/UDISK/ui/FirstTheme/MainWindows/LeftDial/DialMainMenu.qml' > "$OUT/ps.txt"
$A shell 'tail -n 300 /tmp/carui.log' > "$OUT/carui_tail.log"
$A shell 'grep -iE "error|fail|warn|segv|abort|cannot|not " /tmp/carui.log | grep -v awplayer | tail -n 80' > "$OUT/carui_errors.log"
$A shell 'dmesg | tail -n 300' > "$OUT/dmesg.log"
$A shell 'tail -n 200 /tmp/messages' > "$OUT/messages.log"
$A shell 'for f in /sys/class/graphics/fb0/virtual_size /sys/class/graphics/fb0/bits_per_pixel /sys/class/graphics/fb0/stride /sys/class/graphics/fb0/blank; do echo "$f: $(cat $f 2>&1)"; done; ls /sys/class/backlight/ 2>&1; for b in /sys/class/backlight/*; do echo $b; cat $b/brightness $b/actual_brightness $b/max_brightness $b/bl_power 2>&1; done; cat /sys/class/disp/disp/attr/sys 2>&1 | head -60' > "$OUT/display.txt"
$A shell 'cat /dev/fb0' > "$OUT/fb0.raw" 2>/dev/null
$A shell 'cat /dev/shm/qb.json; echo; tail -c 2000 /tmp/zlink.log' > "$OUT/state.txt"
$A shell 'ls -la /dev | grep -iE "tty|goc|disp|fb"; lsmod' > "$OUT/devices.txt"
echo "done $(date)"; ls -la "$OUT"
say "Cluster diagnosis done. You can switch back to the hotspot."
osascript -e 'display notification "Diagnosis done, you can rejoin your usual Wi-Fi" with title "Cluster"'
