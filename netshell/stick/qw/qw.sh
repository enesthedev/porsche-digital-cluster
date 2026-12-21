#!/bin/sh
# Run by CarUi (system()) when this stick is inserted. Once per boot.
# Does: diagnostics log, UI backup, installs netsh (token shell on port 2323) + boot hook.
# Does NOT touch Wi-Fi settings (CarPlay owns wlan0).
[ -e /tmp/qw.ran ] && exit 0
touch /tmp/qw.ran
S=/mnt/exUDISK/qw
(
exec > "$S/log.txt" 2>&1
echo "== start $(date)"; id; uname -a
echo "== backup"
tar -C /mnt/UDISK -cf "$S/ui-backup.tar" ui CarUiSettings.ini CarUiTheme.ini && echo backup-ok
cp /etc/qtapp.sh "$S/qtapp.sh.before"
echo "== install netsh"
mount -o remount,rw / 2>/dev/null
mkdir -p /mnt/UDISK/netsh
cp "$S/netsh" /mnt/UDISK/netsh/netsh.new && chmod 755 /mnt/UDISK/netsh/netsh.new && mv /mnt/UDISK/netsh/netsh.new /mnt/UDISK/netsh/netsh
cp "$S/token" /mnt/UDISK/netsh/token && chmod 600 /mnt/UDISK/netsh/token
if ! grep -q netsh /etc/qtapp.sh; then
  cp /etc/qtapp.sh /etc/qtapp.sh.prenet
  sed -i '1a [ -x /mnt/UDISK/netsh/netsh ] && /mnt/UDISK/netsh/netsh &' /etc/qtapp.sh
fi
grep -n netsh /etc/qtapp.sh
pidof netsh >/dev/null || (setsid /mnt/UDISK/netsh/netsh || /mnt/UDISK/netsh/netsh) >/dev/null 2>&1 </dev/null &
sleep 2
echo "netsh pid: $(pidof netsh)"
echo "== network"
ifconfig 2>/dev/null || ip addr
route -n 2>/dev/null
netstat -ltn 2>/dev/null
grep -E '^(ssid|channel|hw_mode)=' /tmp/hostapd.conf 2>/dev/null
echo "== system"
busybox 2>&1 | tail -n +3 | tr -s ' \n\t' ' '
echo; ps | grep -vE '\[|ps$' | head -60
cat /proc/meminfo | head -3; df -h 2>/dev/null
echo "== done $(date)"
sync
) </dev/null &
exit 0
