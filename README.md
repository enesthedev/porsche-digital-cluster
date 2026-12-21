# Porsche Digital Cluster

A rebuilt user interface, sound set and tooling for an aftermarket 12.3" digital instrument
cluster fitted to a 2006 Porsche Cayenne (955). The unit ships with a generic, partly Chinese UI,
silent or doubled warning chimes, broken fuel averages and no way to personalise it. This repo
holds the replacement UI ("Porsche UI"), the audio shim that makes turn signals and warnings
sound right, and the scripts used to reverse engineer, deploy and debug it.

![Porsche UI in test mode: every lamp lit, trip data, gear R](docs/screenshots/hero-test-mode.png)

> **Unofficial hobby project.** Not affiliated with, endorsed or sponsored by Dr. Ing. h.c. F.
> Porsche AG, the cluster vendor, Allwinner or Apple. See [Disclaimer](#disclaimer).

## Contents

- [The hardware](#the-hardware)
- [What changed](#what-changed)
- [Screenshots](#screenshots)
- [How it works](#how-it-works)
- [Repository layout](#repository-layout)
- [Getting access to the unit](#getting-access-to-the-unit)
- [Deploying](#deploying)
- [Sounds](#sounds)
- [MCU protocol notes](#mcu-protocol-notes)
- [Known limits](#known-limits)
- [License](#license)
- [Disclaimer](#disclaimer)

## The hardware

| | |
|---|---|
| Car | 2006 Porsche Cayenne (955, pre-facelift) |
| Unit | Aftermarket 12.3" IPS cluster, 1920x720, label `HY-1029Y`, sold for 955/957 (2002-2009) |
| SoC | Allwinner H616 / T507 class (`sun50iw9p1`), aarch64 |
| OS | Buildroot 2019.02, Linux 4.9.170. **Not Android**, despite what the box and adb claim |
| UI | `CarUi`, a stripped Qt 5.12.5 binary with all QML compiled into its resources |
| Car data | A separate MCU reads the car and streams frames to the SoC on `/dev/ttyS2` |
| Extras | Wireless CarPlay through a Z-Link module; the unit runs its own Wi-Fi AP for it |

## What changed

**Look and layout**

- New OEM-style main screen: three dials (coolant/oil, tach with speed, clock/fuel) in one
  consistent typeface (Roboto Flex cut to a cluster width, digits tabular so numbers never jump).
- Three-step colour picker for the inner accent, the outer rings and the tach band; saved on the
  unit and kept across restarts.
- A dedicated CarPlay layout with the map in the middle; the cluster switches to it when CarPlay
  connects and back when it drops.
- Right dial pages: trip info or telemetry, switched with the Up key.
- New warning cards and lamp row with self-drawn ISO-style icons (generated from Python, no
  vendor art), a Cayenne 955 line-art silhouette for doors and ride height.
- Boot splash and idle screen replaced.

**Menus**

- The vendor's oval Chinese/English menu is replaced by a dial menu in English and Turkish:
  Trip, Vehicle (warnings, differential locks), Display (brightness, colours, right dial,
  screen mirroring), Settings (time, units, language, Bluetooth, version, service).

**Behaviour**

- Fuel: the MCU's fuel counter wraps at 15 bits, so the vendor's averages stayed at 99.9 or a
  dash forever. The shim now keeps the true total and the UI computes average and instant
  consumption itself; trip A and the average reset on each engine start.
- Temperatures: oil and coolant settle over 150 ms instead of flickering; with the engine off
  they show a dash instead of a fake 0. The coolant needle follows a curve matched to the stock
  955 gauge, the oil value carries a calibration offset.
- Warnings: front belts only (the 955 has no rear belt sensors), the airbag lamp self-test at
  key-on no longer raises a message, door-open only chimes above 5 km/h, parking brake and belt
  warnings only while moving.

**Sound**

- Turn signal tick/tock, warning "diit", gong and door chime are all synthesised from scratch
  (no vendor audio) and mixed into the UI's own audio stream.
- Warning chimes win over the turn signal: the tick ducks by about 12 dB under a chime and a soft
  limiter replaces hard clipping, so overlaps never distort.
- Line-out volume raised to the codec maximum (the stock door chime was barely audible).

## Screenshots

All captures are 1920x720 frames pulled from the unit's framebuffer during development.

| | |
|---|---|
| ![Drive screen in D](docs/screenshots/drive.png) | ![CarPlay layout](docs/screenshots/carplay-layout.png) |
| Drive screen, gear D | CarPlay layout |
| ![Vendor menu](docs/screenshots/vendor-menu.png) | ![New main menu](docs/screenshots/menu-main.png) |
| Vendor menu (before) | New dial menu (after) |
| ![Trip page](docs/screenshots/menu-trip.png) | ![Display page](docs/screenshots/menu-display.png) |
| Trip | Display |
| ![Colours page](docs/screenshots/menu-colours.png) | ![Colour picker](docs/screenshots/menu-colour-picker.png) |
| Colours | Colour picker (tach band) |
| ![Warnings page](docs/screenshots/menu-warnings.png) | ![Bluetooth page](docs/screenshots/menu-bluetooth.png) |
| Active warnings | Bluetooth speakers |

## How it works

The vendor binary stays in place; everything else is swapped around it.

1. **QML override.** `CarUi` loads `qrc:/main.qml` from its embedded resources. A patched copy
   of the binary points that string at `file:/x/m.qml` instead (same length, UTF-16), and `/x` is
   a symlink to `/mnt/UDISK/ui`, a writable partition. The whole UI tree in `carui-mod/` is
   copied there. Translations are redirected the same way (`/x/lang_*.qm`).
2. **Rename.** On the unit the binary runs as `/usr/bin/PorscheUI`, started in a loop by
   `/etc/qtapp.sh` (`rename-porsche-ui.sh` does this once and keeps backups).
3. **Audio shim.** The UI keeps the only PCM device open and running, so no second player can
   make a sound. `turnsound/turnmix.c` is an `LD_PRELOAD` library that hooks tinyalsa's
   `pcm_open` / `pcm_write` and mixes its own sounds into the UI's stream. QML triggers it by
   writing to `/dev/shm/turn` and `/dev/shm/chime` (with `QML_XHR_ALLOW_FILE_WRITE=1`).
4. **Data tap.** The same shim copies everything the UI reads from `/dev/ttyS2` (the MCU link)
   into `/dev/shm/ttyS2.bin`, and keeps the corrected fuel total in `/dev/shm/fuel`. That is how
   the frame map below was built.
5. **Settings.** Colours, right-dial page, odometer and fuel scale, and temperature offsets live
   in `/mnt/UDISK/PorscheUI.ini`. The vendor's `/mnt/UDISK/CarUiSettings.ini` keeps its name
   because the binary opens it by that path.

## Repository layout

```
carui-mod/            The UI tree deployed to /mnt/UDISK/ui
  main.qml            Root window: data smoothing, fuel maths, warning queue, chimes, fonts
  FirstTheme/         Main layout: dials, menus, warning cards, lamp row
  LinkTheme/          CarPlay layout
  oem/                Own art and its generators (icons, silhouettes, splash), test helpers
  fonts/              Roboto/Barlow Cluster fonts (OFL) and the scripts that build them
  lang_*.ts / .qm     English and Turkish translations
turnsound/            LD_PRELOAD audio shim (turnmix.c) and sound generators
chimes/               Generator for the replacement warning chimes
diag/                 Over-the-air diagnostics (collect.sh) and the MCU frame decoder (mcu.py)
netshell/             Token shell for the unit (netsh.c, nsh.py) and the hotspot bridge
deploy.sh             Push UI, shim and sounds, restart, print errors and a live data snapshot
mirror.sh             Watch the cluster screen live on the Mac (framebuffer over adb, ~2 fps)
rename-porsche-ui.sh  One-off: CarUi -> PorscheUI on the unit, with backups
docs/screenshots/     Images used in this README
```

Not in the repo on purpose: the vendor binaries and firmware, the raw resource extraction, device
backups, the Porsche wordmark and logos, and built `.so` files. See [Disclaimer](#disclaimer).

## Getting access to the unit

The unit hides its shell, but it has one:

- The micro-USB port on the board edge is device-mode only. With the ignition on it enumerates
  on a Mac as an Allwinner ADB gadget (`1f3a:1001`), and `adb shell` gives a root shell.
- The external USB-A port takes a USB stick. The UI runs `qw/qw.sh` from the stick through
  `system()` as root, which is how `netshell/stick/qw/qw.sh` installs the token shell without a
  cable.
- `adbd` was patched to listen on TCP 5555 as well as USB, so after that first session
  `adb connect 192.168.1.1:5555` works from the unit's own Wi-Fi AP.
- `netshell/hotspot-adb.sh` puts the unit on a phone hotspot as a second Wi-Fi client (the AP
  stays up for CarPlay), so the Mac keeps internet while talking to the car. Put your SSIDs in
  `netshell/local.env` (gitignored): `HOTSPOT="..."` and `CLUSTER_AP="..."`.

## Deploying

Requirements on the Mac: `adb` and `ffmpeg` (Homebrew), Python 3, and
[zig](https://ziglang.org) for cross-compiling.

```sh
# 1. Build the audio shim for the unit (aarch64, glibc 2.17)
zig cc -target aarch64-linux-gnu.2.17 -shared -fPIC -O2 -o turnsound/libporscheturn.so turnsound/turnmix.c -ldl

# 2. Once per unit: install the patched binary yourself (not distributed here), then rename it
./rename-porsche-ui.sh

# 3. Every change: push UI + shim + sounds, restart, show errors and a live data snapshot
./deploy.sh

# Watch the screen live
./mirror.sh
```

The netshell server builds the same way as a static binary:
`zig cc -target aarch64-linux-musl -static -O2 -o netshell/stick/qw/netsh netshell/netsh.c`.
Create your own token in `netshell/token` (gitignored) before using it.

QML is cached by mtime with one-second resolution, so `deploy.sh` touches changed files before
pushing. Busybox `tar` on the unit has no `-z`, so archives go across uncompressed.

The Porsche wordmark used by the idle screen (`carui-mod/oem/porsche-wordmark.png`) and the
Porsche Design System side-lights icon (`carui-mod/oem/pds/sidelights.svg`, read by
`oem/gen_icons.py`) are not included. Without the wordmark the idle screen stays blank and
logs a QML warning; everything else runs.

## Sounds

Every sound is synthesised from code; regenerate them instead of committing WAVs.

| File | What | Generator |
|---|---|---|
| `turnsound/tick.raw`, `tock.raw` | Turn signal (currently 8-byte silence, the tick is the pearl set below) | `turnsound/make_ticks.py`, `turnsound/fable/make_pearl2.py` |
| `turnsound/warn.raw` | Short 2 kHz "diit" for parking brake, door, belt | `turnsound/make_diit.py` |
| `turnsound/gong.raw`, `door.raw` | Gong and door chime | `turnsound/scheme/make_scheme.py` |
| `/usr/res/audio/NS0x.wav` | Replacement vendor chimes | `chimes/make_chimes.py` |

Raw files are mono 16-bit 44.1 kHz PCM, matching the UI's stream. Never leave one empty: the shim
would read past its buffer. To silence one, keep 8 bytes of zeros.

The vendor UI also plays `NS01-03` and `NS06/07` itself. Those are replaced with silence on the
unit (originals kept as `*.wav.vendor`) so warnings do not sound twice.

## MCU protocol notes

Frames on `/dev/ttyS2`: `0x2E TYPE LEN payload[LEN] CHK`. `diag/mcu.py summary` pulls a capture and
decodes it, `diag/mcu.py watch` prints every byte that changes, live.

| Type | Offset | Field |
|---|---|---|
| `03` | `0x00` | key status (low nibble), gear (high nibble) |
| `03` | `0x02` | hand brake (bit 7) |
| `03` | `0x13` | coolant, raw - 60 °C (this is the car's damped gauge value, not the sensor) |
| `03` | `0x16-0x17` | fuel micro-litre counter, wraps at 15 bits |
| `03` | `0x18` | battery voltage / 10 |
| `03` | `0x19` | oil temperature, °C, no offset (about 12 °C low against a diagnostic tool) |
| `0A` | `0x00` | engine fault (bit 0), airbag (bit 1), coolant low (bit 6) |

When the key status leaves its normal values the vendor UI forces the engine, airbag, coolant and
brake lamps on for 75 ticks: that is the lamp self-test at key-on.

## Known limits

- Real coolant temperature and fault codes are not in the MCU stream; they need OBD (an ELM327
  on the USB-A port is the planned route) or new MCU firmware.
- `oem/test/warn_logic_check.js` predates the latest warning changes and currently fails.
- Tested on one car and one unit revision (MCU 2025-11-27 v7.6.11).

## License

The author's own work (scripts, `turnmix.c`, `netsh.c`, the `oem/` generators and art, and the
author's changes to the QML) is licensed under the
[PolyForm Noncommercial License 1.0.0](LICENSE.md). You may use, change and share it for any
noncommercial purpose: personal projects, hobby builds, study and research. Selling it, shipping
it in a product or using it in paid work needs separate permission from the author.

Vendor-derived files and fonts are not covered by this licence; see below.

## Disclaimer

- This is an unofficial hobby project by a private individual, made to repair and personalise a
  device the author owns. It is not affiliated with, endorsed or sponsored by Dr. Ing. h.c. F.
  Porsche AG, the cluster vendor, Allwinner or Apple. "Porsche", "Cayenne" and "CarPlay" are
  trademarks of their owners and are used only to describe compatibility.
- The QML, `Images/` and `lang/*.qm` under `carui-mod/` derive from the vendor's firmware and
  remain the vendor's property. They are included only for interoperability with a unit the
  user already owns, are not covered by the licence above, and will be removed on request.
- No vendor binaries, firmware or Porsche logos are distributed. You extract or supply your own.
- Fonts under `fonts/` and `carui-mod/fonts/` are under the SIL Open Font License 1.1; the licence
  texts sit next to them.
- **Safety:** this changes an instrument cluster. It is not road-certified, comes with no warranty,
  and you use it at your own risk. Check every warning lamp after a change.
- **Security:** the unit ships with adb open on port 5555 and a default Wi-Fi password. Change the
  password, generate your own netshell token and never expose either.
