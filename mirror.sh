#!/bin/sh
# Cayenne gosterge ekranini Mac'te canli izle (adb, salt okunur). Ctrl+C ile kapat.
# ponytail: ~1-2 fps (pull tabanli); cihazda nc olmadigi icin akis yok.
T=$(mktemp -d)
while :; do
  adb shell 'head -c 5529600 /dev/fb0 | gzip -1 > /tmp/m.gz' >/dev/null &&
  adb pull /tmp/m.gz "$T/m.gz" >/dev/null 2>&1 &&
  gunzip -c "$T/m.gz"
done | ffplay -loglevel error -f rawvideo -pixel_format bgra -video_size 1920x720 -framerate 2 -vf scale=1280:480 -window_title "Cayenne canli" -
