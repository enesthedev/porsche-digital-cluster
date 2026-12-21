#!/bin/sh
# One-off, run once over adb: renames the cluster app on the device from CarUi to Porsche UI.
#   /usr/bin/CarUi            -> /usr/bin/PorscheUI  (old file kept as /usr/bin/CarUi.prename)
#   /usr/lib/libturnmix.so    -> /usr/lib/libporscheturn.so
#   /mnt/UDISK/turnmix.off    -> /mnt/UDISK/porscheturn.off   (flag that mutes the turn sound)
#   /mnt/UDISK/CarUiTheme.ini -> /mnt/UDISK/PorscheUI.ini     (colours, odo scale, right dial)
#   /tmp/carui.log            -> /tmp/porscheui.log
# /mnt/UDISK/CarUiSettings.ini keeps its name: the vendor binary opens it by that path.
# Undo: cp /etc/qtapp.sh.prename /etc/qtapp.sh; mv /mnt/UDISK/PorscheUI.ini /mnt/UDISK/CarUiTheme.ini; restart.
# Then run ./deploy.sh (it already uses the new names) to push the QML that reads PorscheUI.ini.
set -e
adb wait-for-device
adb shell '
set -e
echo "== files that mention CarUi (should only be qtapp.sh):"
grep -rl "CarUi" /etc 2>/dev/null || true
grep -rl "turnmix" /etc 2>/dev/null || true
[ -f /etc/qtapp.sh.prename ] || cp /etc/qtapp.sh /etc/qtapp.sh.prename
cp /usr/bin/CarUi /usr/bin/PorscheUI.new && chmod 755 /usr/bin/PorscheUI.new && mv /usr/bin/PorscheUI.new /usr/bin/PorscheUI
cp /usr/bin/CarUi /usr/bin/CarUi.prename
cp /usr/lib/libturnmix.so /usr/lib/libporscheturn.so
sed -i -e "s#libturnmix\.so#libporscheturn.so#g" -e "s#turnmix\.off#porscheturn.off#g" \
       -e "s#/tmp/carui\.log#/tmp/porscheui.log#g" -e "s#CarUi\([^S.]\)#PorscheUI\1#g" -e "s#CarUi\$#PorscheUI#" /etc/qtapp.sh
if [ -f /mnt/UDISK/turnmix.off ]; then mv /mnt/UDISK/turnmix.off /mnt/UDISK/porscheturn.off; fi
if [ -f /mnt/UDISK/CarUiTheme.ini ] && [ ! -f /mnt/UDISK/PorscheUI.ini ]; then cp /mnt/UDISK/CarUiTheme.ini /mnt/UDISK/PorscheUI.ini; fi
sync
# the running loop already parsed the old script: restart the loop itself (memory: kill parent sh, setsid)
P=$(pidof CarUi || true)
if [ -n "$P" ]; then PP=$(awk "/^PPid/{print \$2}" /proc/$P/status); kill $PP $P; fi
setsid sh /etc/qtapp.sh </dev/null >/dev/null 2>&1 &
sleep 15; echo "== running: PorscheUI pid $(pidof PorscheUI)"
echo "== new qtapp.sh:"; cat /etc/qtapp.sh
echo "== diff:"; diff /etc/qtapp.sh.prename /etc/qtapp.sh || true
' </dev/null
echo "Device renamed. Now run ./deploy.sh to push the QML that reads PorscheUI.ini."
