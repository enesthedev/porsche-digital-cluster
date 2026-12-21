<p align="center">
    <picture>
        <source media="(prefers-color-scheme: dark)" srcset=".github/assets/logo-dark.svg">
        <img src=".github/assets/logo-light.svg" alt="Porsche Digital Cluster" width="300">
    </picture>
</p>

<p align="center">
    A rebuilt interface, sound set and toolkit for the aftermarket 12.3" digital cluster in a 2006 Porsche Cayenne (955).
</p>

<p align="center">
    <img src="docs/screenshots/hero-test-mode.png" alt="Porsche UI in test mode: every lamp lit, trip data, gear R">
</p>

## What you get

- **An OEM-style main screen:** three dials for temperatures, tach with speed, and clock with fuel, in one cluster-cut typeface whose digits never jump.
- **Menus in English and Turkish:** Trip, Vehicle, Display and Settings on a dial menu, replacing the vendor's oval Chinese menu.
- **Your colours:** a three-step picker for the inner accent, the outer rings and the tach band, kept across restarts.
- **CarPlay layout:** the map moves to the middle when CarPlay connects and goes away when it drops.
- **Fuel that works:** average and instant consumption the vendor never showed, reset on every engine start.
- **Honest warnings:** front belts only, no airbag message at the key-on lamp test, door chime above 5 km/h, parking brake and belt only while moving.
- **Sounds made from code:** turn signal, warning "diit", gong and door chime are synthesised, never copied. Chimes win over the turn signal and nothing distorts when they overlap.
- **Wireless development:** adb and a token shell over Wi-Fi, a live screen mirror on the Mac, and one-command deploys.

## Screenshots

| | |
| --- | --- |
| ![Drive screen in D](docs/screenshots/drive.png) | ![CarPlay layout](docs/screenshots/carplay-layout.png) |
| ![Vendor menu](docs/screenshots/vendor-menu.png) | ![New main menu](docs/screenshots/menu-main.png) |
| ![Trip page](docs/screenshots/menu-trip.png) | ![Display page](docs/screenshots/menu-display.png) |
| ![Colours page](docs/screenshots/menu-colours.png) | ![Colour picker](docs/screenshots/menu-colour-picker.png) |
| ![Warnings page](docs/screenshots/menu-warnings.png) | ![Bluetooth page](docs/screenshots/menu-bluetooth.png) |

Drive screen, CarPlay layout, the vendor menu next to the new one, then Trip, Display, Colours, the colour picker, active warnings and Bluetooth. All frames come straight from the unit's framebuffer.

## The hardware

| Part   | What it is                                                                                  |
| ------ | ------------------------------------------------------------------------------------------- |
| Car    | 2006 Porsche Cayenne (955, pre-facelift)                                                    |
| Unit   | Aftermarket 12.3" IPS cluster, 1920x720, label `HY-1029Y`, sold for 955/957                 |
| SoC    | Allwinner H616 / T507 class (`sun50iw9p1`), aarch64                                         |
| OS     | Buildroot 2019.02 on Linux 4.9. Not Android, whatever the box and adb say                   |
| UI     | `CarUi`, a stripped Qt 5.12.5 binary with all its QML compiled in                           |
| Data   | A separate MCU reads the car and streams frames to the SoC on `/dev/ttyS2`                  |
| Extras | Wireless CarPlay through a Z-Link module, which runs the unit's own Wi-Fi access point      |

## How it works

The vendor binary stays on the unit; everything around it is replaced.

- **QML override:** a patched copy of the binary loads `file:/x/m.qml` instead of `qrc:/main.qml`, and `/x` points at `/mnt/UDISK/ui`, where `carui-mod/` is deployed. Translations are redirected the same way.
- **Rename:** the binary runs as `/usr/bin/PorscheUI`, started in a loop by `/etc/qtapp.sh`.
- **Audio shim:** the UI holds the only PCM device, so `turnsound/turnmix.c` is preloaded into it and mixes its own sounds into the UI's stream. QML triggers it through `/dev/shm/turn` and `/dev/shm/chime`.
- **Data tap:** the same shim copies the MCU link into `/dev/shm/ttyS2.bin` and keeps the true fuel total in `/dev/shm/fuel`.
- **Settings:** colours, the right dial page, odometer and fuel scale and temperature offsets live in `/mnt/UDISK/PorscheUI.ini`.

## Getting started

You need `adb` and `ffmpeg` (Homebrew), Python 3 and [zig](https://ziglang.org) on the Mac, a unit you can reach over adb, and your own patched binary: no vendor files ship here.

```bash
git clone https://github.com/enesthedev/porsche-digital-cluster.git
cd porsche-digital-cluster
zig cc -target aarch64-linux-gnu.2.17 -shared -fPIC -O2 -o turnsound/libporscheturn.so turnsound/turnmix.c -ldl
./rename-porsche-ui.sh
./deploy.sh
```

`rename-porsche-ui.sh` runs once per unit and keeps backups. `deploy.sh` pushes the UI, the shim and the sounds, restarts the UI and prints any QML errors with a live data snapshot.

To reach the unit the first time, plug the board's micro-USB into the Mac with the ignition on: it shows up as an Allwinner adb gadget with a root shell. After that, adb also listens on port 5555 over the unit's own Wi-Fi.

## Everyday work

| To                                   | Do                                                                              |
| ------------------------------------ | ------------------------------------------------------------------------------- |
| Push a change to the car             | `./deploy.sh`                                                                   |
| Watch the cluster on the Mac         | `./mirror.sh`                                                                   |
| Keep internet while connected        | Set `HOTSPOT` and `CLUSTER_AP` in `netshell/local.env`, run `netshell/hotspot-adb.sh` |
| Read what the MCU sends              | `python3 diag/mcu.py summary`, or `watch` for live byte changes                 |
| Collect diagnostics over Wi-Fi       | `diag/collect.sh`                                                               |
| Change a sound                       | Edit and run its generator in `turnsound/` or `chimes/`, then deploy            |
| Edit the English or Turkish text     | `carui-mod/lang_*.ts`, then rebuild the `.qm` files with `lrelease`             |
| Regenerate the icons                 | `python3 carui-mod/oem/gen_icons.py`                                            |

The Porsche wordmark for the idle screen (`carui-mod/oem/porsche-wordmark.png`) and the side-lights source icon (`carui-mod/oem/pds/sidelights.svg`) are not included: add your own. Without the wordmark the idle screen stays blank and everything else runs.

## MCU frames

Frames on `/dev/ttyS2` look like `0x2E TYPE LEN payload[LEN] CHK`.

| Type | Offset      | Field                                                                 |
| ---- | ----------- | --------------------------------------------------------------------- |
| `03` | `0x00`      | Key status in the low nibble, gear in the high nibble                 |
| `03` | `0x02`      | Hand brake, bit 7                                                     |
| `03` | `0x13`      | Coolant, raw minus 60 °C: the car's damped gauge value, not the sensor |
| `03` | `0x16-0x17` | Fuel micro-litre counter, wraps at 15 bits                            |
| `03` | `0x18`      | Battery voltage times 10                                              |
| `03` | `0x19`      | Oil temperature in °C, about 12 °C below a diagnostic tool            |
| `0A` | `0x00`      | Engine fault bit 0, airbag bit 1, coolant low bit 6                   |

Real coolant temperature and fault codes are not in this stream. They need OBD or new MCU firmware, which is the next step.

## License

The author's own work is under the [PolyForm Noncommercial License 1.0.0](LICENSE.md): use, change and share it for personal, hobby, study and research use. Selling it, shipping it in a product or using it in paid work needs permission from the author.

The QML, `Images/` and `lang/*.qm` under `carui-mod/` derive from the vendor's firmware and stay the vendor's property. They are here only to work with a unit you already own, the licence above does not cover them, and they come down on request. Fonts are under the SIL Open Font License 1.1, with the licence next to them.

This is an unofficial hobby project, not affiliated with or endorsed by Dr. Ing. h.c. F. Porsche AG, the cluster vendor, Allwinner or Apple. "Porsche", "Cayenne" and "CarPlay" are their owners' trademarks and only describe compatibility. It changes an instrument cluster, is not road-certified and comes with no warranty: check every warning lamp after a change. The unit ships with adb open on port 5555 and a default Wi-Fi password, so change the password and keep your netshell token private.
