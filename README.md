<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/mark-dark.svg">
    <img src=".github/assets/mark-light.svg" alt="Porsche Digital Cluster logo" width="120">
  </picture>
</p>

<h1 align="center">Porsche Digital Cluster</h1>

<p align="center">
  A rebuilt interface, sound set and toolkit for an aftermarket digital cluster in a 2006 Porsche Cayenne.
</p>

<p align="center">
  <a href="#features">Features</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#hardware">Hardware</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#everyday-work">Everyday work</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#license">License</a>
</p>

<p align="center">
  <img src="docs/screenshots/hero-test-mode.png" alt="Porsche UI in test mode: every lamp lit, trip data, gear R">
</p>

The car is a 2006 Cayenne (955) fitted with an aftermarket 12.3" cluster. The unit came with a generic, partly Chinese interface, warning chimes that were silent or doubled, fuel averages stuck at a dash and no way to make it your own. This repository holds the replacement interface (Porsche UI), the audio shim behind the turn signal and warning sounds, and the scripts used to take the unit apart, deploy to it and debug it. Interface text is in English and Turkish.

## Features

- **Main screen.** Three dials (temperatures, tach with speed, clock with fuel) in one cluster-cut typeface whose digits never jump, and a lamp row of self-drawn ISO-style icons.
- **Menus.** Trip, Vehicle, Display and Settings on a dial menu in English and Turkish, replacing the vendor's oval menu.
- **Colours.** A three-step picker for the inner accent, the outer rings and the tach band, kept across restarts.
- **CarPlay layout.** The map moves to the middle when CarPlay connects and leaves when it drops.
- **Fuel.** Average and instant consumption, which the vendor never showed, reset on every engine start.
- **Warnings.** Front belts only, no airbag message at the key-on lamp test, door chime above 5 km/h, parking brake and belt warnings only while moving.
- **Sound.** Turn signal, warning "diit", gong and door chime are synthesised from code. Chimes win over the turn signal, and overlaps never distort.
- **Wireless development.** adb and a token shell over Wi-Fi, a live screen mirror on the Mac and one-command deploys.

## Screenshots

| | |
| --- | --- |
| ![Drive screen in D](docs/screenshots/drive.png) | ![CarPlay layout](docs/screenshots/carplay-layout.png) |
| ![Vendor menu](docs/screenshots/vendor-menu.png) | ![New main menu](docs/screenshots/menu-main.png) |
| ![Trip page](docs/screenshots/menu-trip.png) | ![Display page](docs/screenshots/menu-display.png) |
| ![Colours page](docs/screenshots/menu-colours.png) | ![Colour picker](docs/screenshots/menu-colour-picker.png) |
| ![Warnings page](docs/screenshots/menu-warnings.png) | ![Bluetooth page](docs/screenshots/menu-bluetooth.png) |

Drive screen and CarPlay layout; the vendor menu next to the new one; then Trip, Display, Colours, the colour picker, active warnings and Bluetooth. Every frame comes straight from the unit's framebuffer.

## Hardware

| Part   | What it is                                                                             |
| ------ | -------------------------------------------------------------------------------------- |
| Car    | 2006 Porsche Cayenne (955, pre-facelift)                                               |
| Unit   | Aftermarket 12.3" IPS cluster, 1920x720, label `HY-1029Y`, sold for 955/957            |
| SoC    | Allwinner H616 / T507 class (`sun50iw9p1`), aarch64                                    |
| OS     | Buildroot 2019.02 on Linux 4.9. Not Android, whatever the box and adb say              |
| UI     | `CarUi`, a stripped Qt 5.12.5 binary with all its QML compiled in                      |
| Data   | A separate MCU reads the car and streams frames to the SoC on `/dev/ttyS2`             |
| Extras | Wireless CarPlay through a Z-Link module, which runs the unit's own Wi-Fi access point |

## Getting started

You need `adb` and `ffmpeg` (Homebrew), Python 3 and [zig](https://ziglang.org) on the Mac, plus your own patched copy of the vendor binary: no vendor files ship here.

```bash
zig cc -target aarch64-linux-gnu.2.17 -shared -fPIC -O2 -s -pthread \
  -o turnsound/libporscheturn.so turnsound/turnmix.c -ldl   # the audio shim
./rename-porsche-ui.sh   # once per unit: CarUi becomes PorscheUI, with backups
./deploy.sh              # UI, shim and sounds to the car, restart, errors and live data
```

To reach the unit the first time, plug the board's micro-USB into the Mac with the ignition on: it shows up as an Allwinner adb gadget with a root shell. After that, adb also listens on port 5555 over the unit's own Wi-Fi.

The Porsche wordmark for the idle screen (`carui-mod/oem/porsche-wordmark.png`) and the side-lights source icon (`carui-mod/oem/pds/sidelights.svg`) are not included; add your own. Without the wordmark the idle screen stays blank and everything else runs.

## Everyday work

```bash
./deploy.sh                       # push a change to the car
./mirror.sh                       # watch the cluster live on the Mac
netshell/hotspot-adb.sh           # keep internet: the unit joins your phone hotspot
python3 diag/mcu.py summary       # decode what the MCU sends (watch: live byte changes)
diag/collect.sh                   # collect diagnostics over Wi-Fi
python3 carui-mod/oem/gen_icons.py   # regenerate the warning icons
```

`hotspot-adb.sh` reads `HOTSPOT` and `CLUSTER_AP` from `netshell/local.env`, which stays out of git. Sounds come from the generators in `turnsound/` and `chimes/`; edit one, run it, then deploy. Interface text lives in `carui-mod/lang_*.ts`; rebuild the `.qm` files with `lrelease` after a change.

## How it works

- **QML override.** A patched copy of the binary loads `file:/x/m.qml` instead of `qrc:/main.qml`, and `/x` points at `/mnt/UDISK/ui`, where `carui-mod/` is deployed. Translations are redirected the same way.
- **Rename.** The binary runs as `/usr/bin/PorscheUI`, started in a loop by `/etc/qtapp.sh`.
- **Audio shim.** `turnsound/turnmix.c` is preloaded into the UI and plays every sound on its own thread, opening the sound card only while something plays. The vendor's own sounds never reach the card. QML triggers it through `/dev/shm/turn` and `/dev/shm/chime`.
- **Data tap.** The same shim copies the MCU link into `/dev/shm/ttyS2.bin` and keeps the true fuel total in `/dev/shm/fuel`.
- **Settings.** Colours, the right dial page, odometer and fuel scale and temperature offsets live in `/mnt/UDISK/PorscheUI.ini`.

MCU frames on `/dev/ttyS2` look like `0x2E TYPE LEN payload[LEN] CHK`:

| Type | Offset      | Field                                                                  |
| ---- | ----------- | ---------------------------------------------------------------------- |
| `03` | `0x00`      | Key status in the low nibble, gear in the high nibble                  |
| `03` | `0x02`      | Hand brake, bit 7                                                      |
| `03` | `0x13`      | Coolant, raw minus 60 °C: the car's damped gauge value, not the sensor |
| `03` | `0x16-0x17` | Fuel micro-litre counter, wraps at 15 bits                             |
| `03` | `0x18`      | Battery voltage times 10                                               |
| `03` | `0x19`      | Oil temperature in °C, about 12 °C below a diagnostic tool             |
| `0A` | `0x00`      | Engine fault bit 0, airbag bit 1, coolant low bit 6                    |

Real coolant temperature and fault codes are not in this stream. They need OBD or new MCU firmware, which is the next step.

## License

- [LICENSE.md](LICENSE.md): the author's own work is under the PolyForm Noncommercial License 1.0.0. Use, change and share it for personal, hobby, study and research use; selling it, shipping it in a product or using it in paid work needs permission from the author.
- The QML, `Images/` and `lang/*.qm` under `carui-mod/` derive from the vendor's firmware and stay the vendor's property. They are here only to work with a unit you already own, the licence above does not cover them, and they come down on request.
- Fonts are under the SIL Open Font License 1.1, with the licence next to them.

This is an unofficial hobby project, not affiliated with or endorsed by Dr. Ing. h.c. F. Porsche AG, the cluster vendor, Allwinner or Apple; "Porsche", "Cayenne" and "CarPlay" are their owners' trademarks. It changes an instrument cluster, is not road-certified and comes with no warranty: check every warning lamp after a change. The unit ships with adb open on port 5555 and a default Wi-Fi password, so change the password and keep your netshell token private.
