#!/bin/sh
# Bridge the cluster onto the phone hotspot so the Mac keeps internet during development.
# Mac: join the cluster AP -> adb -> board joins the phone hotspot on p2p0 (wlan0 keeps the CarPlay AP)
#      -> Mac back on the hotspot -> adb connect to the board's hotspot IP.
# The Mac always returns to the hotspot, even when a step fails. Board IP is written to netshell/board_ip.
DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f "$DIR/local.env" ] && . "$DIR/local.env"   # HOTSPOT=..., CLUSTER_AP=... (gitignored)
HOTSPOT="${HOTSPOT:?set HOTSPOT to your phone hotspot SSID}"
AP_PSK="${AP_PSK:-12345678}"   # vendor default; change it on the unit
LOG=$DIR/hotspot-adb.log
exec >"$LOG" 2>&1
echo "start $(date)"
PSK=""
back_to_hotspot() {
  if [ -z "$PSK" ]; then networksetup -setairportnetwork en0 "$HOTSPOT"; else networksetup -setairportnetwork en0 "$HOTSPOT" "$PSK"; fi
  for i in $(seq 1 30); do ping -c1 -t2 1.1.1.1 >/dev/null 2>&1 && { echo "internet back $(date)"; return 0; }; sleep 2; done
  echo "WARNING: no internet after rejoining hotspot"
}
trap back_to_hotspot EXIT

joined=""
for ssid in "${CLUSTER_AP:?set CLUSTER_AP to the cluster Wi-Fi name}"; do
  networksetup -setairportnetwork en0 "$ssid" "$AP_PSK" && { joined=$ssid; break; }
done
[ -n "$joined" ] || { echo "could not join cluster AP"; exit 1; }
echo "joined $joined"
for i in $(seq 1 36); do   # AP appears ~107 s after boot
  nc -z -G 2 192.168.1.1 5555 2>/dev/null && break; sleep 5
done
nc -z -G 2 192.168.1.1 5555 || { echo "board 192.168.1.1:5555 not reachable"; route -n get 192.168.1.1 | grep interface; exit 1; }
echo "board reachable $(date)"
adb disconnect 192.168.1.1:5555 >/dev/null 2>&1; adb connect 192.168.1.1:5555
A="adb -s 192.168.1.1:5555"
PSK=$($A shell "sed -n 's/^[[:space:]]*psk=\"\(.*\)\"/\1/p' /etc/wpa_sta.conf" | tr -d '\r')
[ -n "$PSK" ] && echo "hotspot psk read from board" || echo "no psk in /etc/wpa_sta.conf, will rely on keychain"
$A shell '
# always rejoin: after an ignition cycle p2p0 can keep a stale address with no link
killall wpa_supplicant udhcpc 2>/dev/null; sleep 1; ip addr flush dev p2p0 2>/dev/null
ifconfig p2p0 up
wpa_supplicant -B -Dnl80211 -ip2p0 -c /etc/wpa_sta.conf
udhcpc -i p2p0 -b -q -t 10 >/dev/null 2>&1
ip=""; for i in $(seq 1 30); do ip=$(ip -4 addr show p2p0 | sed -n "s/.*inet \([0-9.]*\).*/\1/p"); [ -n "$ip" ] && break; sleep 1; done
echo "BOARD_IP=$ip"; iw dev 2>/dev/null | grep -E "Interface|ssid|type"
' | tr -d '\r' | tee /tmp/board_hotspot.txt
BIP=$(sed -n 's/^BOARD_IP=//p' /tmp/board_hotspot.txt)
back_to_hotspot; trap - EXIT
[ -n "$BIP" ] || { echo "board got no hotspot IP"; exit 1; }
echo "$BIP" > $DIR/board_ip
adb disconnect >/dev/null 2>&1
for i in $(seq 1 10); do adb connect "$BIP:5555" | grep -q connected && break; sleep 3; done
adb devices
adb -s "$BIP:5555" shell 'uname -n; pidof CarUi PorscheUI' && echo "OK $BIP:5555 $(date)"
