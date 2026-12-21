#!/bin/sh
# Push UI + shim + sounds to the cluster, restart Porsche UI, print errors and a live qbridge snapshot.
# Needs the device rename done once (./rename-porsche-ui.sh).
set -e
cd "$(dirname "$0")"
adb wait-for-device
cp carui-mod/main.qml carui-mod/m.qml
find carui-mod -name '*.qml' -newer /tmp/.carui_deployed -exec touch {} + 2>/dev/null || true
tar -C carui-mod -cf /tmp/ui.tar --exclude='*.ts' --exclude='._*' .
adb push /tmp/ui.tar /tmp/ui.tar >/dev/null
adb push turnsound/libporscheturn.so /tmp/libporscheturn.so >/dev/null
for f in tick tock warn gong door; do adb push turnsound/$f.raw /usr/res/audio/$f.raw >/dev/null; done
adb shell 'cd /mnt/UDISK/ui && tar -xf /tmp/ui.tar && { cp /usr/lib/libporscheturn.so /usr/lib/libporscheturn.so.prev 2>/dev/null || true; } && cp /tmp/libporscheturn.so /usr/lib/libporscheturn.so.new && mv /usr/lib/libporscheturn.so.new /usr/lib/libporscheturn.so && sync
P=$(pidof PorscheUI || pidof CarUi); kill $P; sleep 15; echo pid $(pidof PorscheUI)
grep -iE "error|unavailable|Expected|is not" /tmp/porscheui.log | grep -v awplayer | tail -5; cat /dev/shm/qb.json' </dev/null
touch /tmp/.carui_deployed
