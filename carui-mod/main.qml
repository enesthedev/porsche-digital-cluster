import QtQuick 2.9
import QtQuick.Window 2.2
import Qt.labs.settings 1.1
import QtGraphicalEffects 1.0
import "FirstTheme/MainWindows"

Window {
    id: idRoot
    visible: true
    width: 1920
    height: 720
    property int themeIndex: qbridge.layout

    // Global accent colour, read everywhere as idRoot.themeColor. Set by LeftDial/DialCarSettingThemeColor.qml.
    property color themeColor: "#d81b8c"
    // Outer ring (bezel) colour of all five dials; default = the stock silver.
    property color themeColor2: "#b4b7c0"
    // Tachometer numeral band (the ring behind 0-8); black = off.
    property color themeColor3: "#000000"
    // ---- Colour harmony with the user-picked theme colours ------------------------------------------
    // onColor(c): readable foreground for a background c (WCAG relative luminance): near-white on dark fills,
    //             black on light ones. Always >= 4.5:1 (at the crossover luminance 0.179 both choices give 4.58:1).
    // tint(c, k): muted companion of a theme colour for secondary text, units and hairlines:
    //             k > 0 mixes toward white, k < 0 toward black, |k| = 0..1 (0 returns c).
    // contrast(a, b): WCAG contrast ratio, 1..21.
    function lum(c) {
        function ch(x) { return x <= 0.03928 ? x / 12.92 : Math.pow((x + 0.055) / 1.055, 2.4) }
        return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b)
    }
    function contrast(a, b) { var la = lum(a), lb = lum(b); return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05) }
    function onColor(c) { return lum(c) > 0.179 ? "#000000" : "#ffffff" }
    function tint(c, k) {
        var t = k >= 0 ? 1 : 0, a = Math.min(1, Math.abs(k))
        return Qt.rgba(c.r + (t - c.r) * a, c.g + (t - c.g) * a, c.b + (t - c.b) * a, 1)
    }
    // secondary tone on a fill (units, labels): the fill's own hue pulled most of the way toward the text colour
    function onColorMuted(c) { return lum(c) > 0.179 ? tint(c, -0.72) : tint(c, 0.62) }
    // Colour behind the text in the tachometer's centre and bottom opening. The face is near-black today; whoever
    // paints a filled centre sets this, and everything drawn over it follows through centerText / centerMuted.
    property color centerFill: "#0a0a0c"
    readonly property color centerText: onColor(centerFill)
    readonly property color centerMuted: onColorMuted(centerFill)
    // ISO red / amber icons need a dark plate when the fill itself is red- or amber-like, or simply light
    // ISO 2575 telltale colours, shared by every icon tint
    readonly property color isoRed: "#ff3b30"
    readonly property color isoAmber: "#ffb000"
    readonly property color isoGreen: "#34d058"
    readonly property color isoBlue: "#3d8bff"
    readonly property color isoWhite: "#f4f5f7"
    readonly property bool centerNeedsPlate: contrast(centerFill, isoRed) < 3 || contrast(centerFill, isoAmber) < 3

    Settings {
        fileName: "/mnt/UDISK/PorscheUI.ini"
        category: "theme"
        property alias color: idRoot.themeColor
        property alias color2: idRoot.themeColor2
        property alias color3: idRoot.themeColor3
    }
    // Turn-signal sound: libporscheturn.so (LD_PRELOAD) mixes tick/tock when /dev/shm/turn changes.
    Connections {
        target: qbridge
        // LAMP lines: timing log for lamp latency checks (grep LAMP /tmp/porscheui.log)
        onLight_leftChanged: { idRoot.turnSound(); console.log("LAMP", Date.now(), "left", qbridge.light_left) }
        onLight_rightChanged: { idRoot.turnSound(); console.log("LAMP", Date.now(), "right", qbridge.light_right) }
        onLight_highChanged: console.log("LAMP", Date.now(), "high", qbridge.light_high)
    }
    // debug: live qbridge snapshot for on-car verification (cat /dev/shm/qb.json)
    Timer { running: true; repeat: true; interval: 500
        onTriggered: { var o = {}; var k = ["speed", "rpm", "gear", "manual_gear", "odo", "endurance_mileage", "fuel_level", "engin_temprature", "e_oil_temperature", "bat_vol", "ambient_temprature", "alevel_oil", "alevel_speed", "alevel_brake", "trip_a", "trip_b", "trip_auto", "fuel_consumption_instantaneous", "fuel_consumption_trip_a", "fuel_consumption_trip_auto", "light_small", "light_small_off", "light_left", "light_right", "light_dipped", "light_high", "light_front_frog", "light_rear_frog", "door_left_front", "door_right_front", "door_left_rear", "door_right_rear", "rear_tail_box", "door_hood", "foot_brake", "engine_fault", "air_bag_warning", "belt_warning", "tpms_warning", "eps_warning", "fuel_low_warning", "coolant_low_warning", "hand_brake", "brake_system_warning", "abs_warning", "bat_fault", "engine_oil_low", "engine_oil_level", "oil_service", "belt_fl", "belt_fr", "key_status", "driver_mode", "config_cruise_status", "config_cruise_speed", "config_chassis_mode", "config_chassis_level", "config_sport", "tip_ico_index", "warning_cur", "config_diff_lock", "config_fraction_mode", "fraction_gear"]; for (var i = 0; i < k.length; i++) o[k[i]] = qbridge[k[i]]
            var x = new XMLHttpRequest(); x.open("PUT", "file:///dev/shm/qb.json"); x.send(JSON.stringify(o)) } }
    function turnSound() {
        var x = new XMLHttpRequest()
        x.open("PUT", "file:///dev/shm/turn")
        x.send((qbridge.light_left || qbridge.light_right) ? "1" : "0")
    }
    // door open at a standstill: the shim mutes Porsche UI's own tick (it plays NS06/07 for a door, not only the flasher)
    readonly property bool doorQuiet: doorOpen && !(v("speed") > 5)
    onDoorQuietChanged: doorQuietWrite()
    function doorQuietWrite() { var x = new XMLHttpRequest(); x.open("PUT", "file:///dev/shm/doorquiet"); x.send(doorQuiet ? "1" : "0") }
    // ---- Vehicle data indirection + test mode ------------------------------------------------------
    // Every warning / telltale / gauge reads idRoot.v("name"): a test override when one is set, else qbridge[name].
    //   testFile: /dev/shm/wtest.json, polled every 500 ms, e.g. {"engine_oil_low":2,"speed":30,"hand_brake":true}
    //             (delete the file, or write {}, to end the test)
    //   testMenu: Test Mode (Service > Test Mode, testMode below); wins over the file
    property var testFile: ({})
    property var testMenu: ({})
    property string testFileText: ""
    function v(name) {
        var o = testMenu[name]
        if (o !== undefined) return o
        o = testFile[name]
        return o !== undefined ? o : qbridge[name]
    }
    // CarPlay auto switch: when the phone session starts (ZlinkState 4 = started; 0 init, 1 authorise, 2 waiting,
    // 3 starting, 5 failed, 6 ended) and CarPlay is the mirroring source (is_carplay_view), show the CarPlay layout (2);
    // when the session ends, go back to the main layout (0), unless the driver changed layout with Down meanwhile.
    property bool autoCarplay: false
    // (a binding, not Connections: a handler for the capitalised ZlinkState signal did not fire in the Qt 6 emulator)
    readonly property int zlinkState: qbridge.ZlinkState === undefined ? 0 : qbridge.ZlinkState
    onZlinkStateChanged: {
        if (zlinkState === 4) {
            if (qbridge.layout !== 2 && qbridge.is_carplay_view) { qbridge.layout = 2; autoCarplay = true }
        } else if (autoCarplay) {
            if (qbridge.layout === 2) qbridge.layout = 0
            autoCarplay = false
        }
    }
    // Test Mode (Service > Test Mode): every lamp on, needles and gauges sweep, gear cycles P R N D M, turn signals
    // blink, then the warning cards one after another (3 s each, with their chimes). One 150 ms timer rebuilds
    // testMenu; the needles' own Behaviors smooth the steps. Ends from the menu or when the car really moves (> 5 km/h).
    property bool testMode: false
    property int testTick: 0
    onTestModeChanged: { testTick = 0; if (!testMode) testMenu = ({}) }
    Connections {
        target: qbridge
        onSpeedChanged: if (qbridge.speed > 5) idRoot.testMode = false
    }
    readonly property var testLamps: ({ light_small: true, light_dipped: true, light_high: true, light_front_frog: true,
        light_rear_frog: true, config_zz_off: true, tpms_warning: true, config_cruise_status: 2, config_cruise_speed: 100,
        belt_fl: 2, belt_fr: 2, belt_rl: 2, belt_rm: 1, belt_rr: 2, endurance_mileage: 350, bat_vol: 118 })
    // warning cards in turn; the first two steps (6 s) have them all on at once
    readonly property var testFaults: [{ brake_system_warning: true }, { engine_oil_low: 2 }, { coolant_low_warning: true },
        { bat_fault: true }, { air_bag_warning: true }, { hand_brake: true }, { door_left_front: true, door_right_rear: true },
        { belt_warning: true }, { engine_fault: true }, { abs_warning: true }, { eps_warning: true }, { engine_oil_low: 1 },
        { fuel_low_warning: true }, { oil_service: true }]
    Timer {
        interval: 150; repeat: true; running: idRoot.testMode
        onTriggered: {
            var ms = ++idRoot.testTick * 150, o = {}, k, i
            function tri(period) { var x = (ms % period) / period; return x < 0.5 ? x * 2 : 2 - x * 2 }   // 0..1..0
            for (k in idRoot.testLamps) o[k] = idRoot.testLamps[k]
            var step = Math.floor(ms / 3000) % (idRoot.testFaults.length + 2)
            for (i = 0; i < idRoot.testFaults.length; i++)
                if (step < 2 || step - 2 === i) for (k in idRoot.testFaults[i]) o[k] = idRoot.testFaults[i][k]
            var g = tri(5000)
            o.speed = Math.round(g * 240)
            o.rpm = Math.round(800 + g * 6400)            // up to the 7200 rpm redline
            o.fuel_level = Math.round(5 + tri(8000) * 80)
            o.e_oil_temperature = Math.round(60 + tri(7000) * 90)
            o.engin_temprature = Math.round(60 + tri(9000) * 70)
            o.gear = [0, 1, 2, 3, 5][Math.floor(ms / 1500) % 5]
            o.manual_gear = o.gear === 5 ? 1 + Math.floor(ms / 1500) % 6 : 0
            o.light_left = o.light_right = Math.floor(ms / 450) % 2 === 0
            idRoot.testMenu = o
        }
    }
    Timer { running: true; repeat: true; interval: 500
        onTriggered: {
            var x = new XMLHttpRequest()
            x.onreadystatechange = function() {
                if (x.readyState !== XMLHttpRequest.DONE || x.responseText === idRoot.testFileText) return
                var o = {}
                try { if (x.responseText !== "") o = JSON.parse(x.responseText) } catch (e) { return }   // half-written: keep the last good one
                idRoot.testFileText = x.responseText
                idRoot.testFile = (o && typeof o === "object") ? o : {}
            }
            x.open("GET", "file:///dev/shm/wtest.json"); x.send()
        }
    }

    // ---- Odometer: every odometer read-out goes through odoKm() ------------------------------------
    // The MCU reports the 955's km count multiplied by 1.609 (306102 raw at a true 190 203 km), so scale it back.
    // Calibrate in /mnt/UDISK/PorscheUI.ini:  [odo]  scale=0.621371   (true km / raw value), then restart the UI.
    property real odoScale: 0.621371
    Settings {
        fileName: "/mnt/UDISK/PorscheUI.ini"
        category: "odo"
        property alias scale: idRoot.odoScale
    }
    function odoKm() { return Math.round(v("odo") * odoScale) }

    // ---- Fuel: average + instant consumption are ours ------------------------------------------------
    // The MCU's µL fuel counter wraps 0xFFFF -> 0x8000 and the vendor parser drops it ("fuel inc error"), so its
    // trip averages never fill. The turn-sound shim keeps the real total in /dev/shm/fuel ("<µL> <ms>").
    // Distance comes from the (calibrated) odometer; the trip restarts with the vendor trip A (trip_a drops).
    // Calibrate after a fill-up in /mnt/UDISK/PorscheUI.ini:  [fuel]  scale=1.0  (pump litres / shown litres).
    property real fuelScale: 1.0
    property real fuelTripL: 0          // litres since trip start
    property real fuelOdo0: -1          // raw odo at trip start
    property real fuelTripA: -1         // last trip_a seen, to spot a reset
    property real fuelLph: 0            // smoothed l/h
    property real fuelUl: -1; property real fuelMs: 0
    property real fuelTripS: 0          // engine-running seconds since trip start
    readonly property real fuelTripKm: fuelOdo0 >= 0 && v("odo") > 0 ? (v("odo") - fuelOdo0) * odoScale : 0
    // l/100 km; NaN = not enough data (under 2 km, or standing for the instant value)
    readonly property real fuelAvg: fuelTripKm >= 2 ? fuelTripL / fuelTripKm * 100 : NaN
    // trip read-out: counts from engine start; l/h (gal/h) until 2 km are driven, then l/100 km (mpg)
    readonly property bool fuelAvgIdle: !(fuelTripKm >= 2)
    readonly property string fuelAvgText: !fuelAvgIdle ? fuelText(fuelAvg)
        : fuelTripS >= 10 ? (fuelTripL / fuelTripS * 3600 / (qbridge.unit_km ? 1 : 3.785)).toFixed(1) : "– –"
    readonly property string fuelAvgUnit: fuelAvgIdle ? (qbridge.unit_km ? "l/h" : "gal/h") : (qbridge.unit_km ? "l/100km" : "mpg")
    readonly property real fuelInst: v("speed") >= 3 ? fuelLph / v("speed") * 100 : NaN
    // instant read-out: l/100 km (mpg) while moving, l/h (gal/h) at idle standing still
    readonly property bool fuelIdle: !(v("speed") >= 3) && engineRunning && fuelLph > 0
    readonly property string fuelInstText: fuelIdle ? (qbridge.unit_km ? fuelLph : fuelLph / 3.785).toFixed(1) : fuelText(fuelInst)
    readonly property string fuelInstUnit: fuelIdle ? (qbridge.unit_km ? "l/h" : "gal/h") : (qbridge.unit_km ? "l/100km" : "mpg")
    function fuelText(c) {      // l/100 km -> display string in the user's unit, "– –" when unknown/out of range
        if (!(c >= 0.1) || c > 99.9) return "– –"
        return (qbridge.unit_km ? c : 235.22 / c).toFixed(1)
    }
    Settings {
        id: fuelStore
        fileName: "/mnt/UDISK/PorscheUI.ini"
        category: "fuel"
        property alias scale: idRoot.fuelScale
        property real tripL: 0
        property real odo0: -1
        property real tripS: 0
        Component.onCompleted: { idRoot.fuelTripL = tripL; idRoot.fuelOdo0 = odo0; idRoot.fuelTripS = tripS }
    }
    function fuelSave() { fuelStore.tripL = fuelTripL; fuelStore.odo0 = fuelOdo0; fuelStore.tripS = fuelTripS }
    // Trip = this drive: every engine start clears trip A (distance, time, avg speed) and our fuel average.
    // A start counts only after 2 s+ of key 6 (ignition on, engine off), so a key_status flicker mid-drive or
    // a UI restart with the engine running (key goes 0 -> 7, never 6) keeps the trip.
    readonly property int keyNow: qbridge.key_status
    property bool tripArmed: false
    Timer { id: tripArm; interval: 2000; onTriggered: idRoot.tripArmed = true }
    onKeyNowChanged: {
        if (keyNow == 6) tripArm.restart()
        else tripArm.stop()
        if (keyNow == 7 && tripArmed) {
            qbridge.tripClear(0)
            if (v("odo") > 0) fuelOdo0 = v("odo")
            fuelTripL = 0; fuelTripS = 0; fuelSave()
        }
        if (keyNow == 7) tripArmed = false
    }
    Timer { interval: 60000; repeat: true; running: true; onTriggered: idRoot.fuelSave() }   // spare the flash: once a minute
    function fuelSample(text) {
        var p = text.split(" "), ul = parseFloat(p[0]), ms = parseFloat(p[1])
        if (!(ul >= 0) || !(ms > 0)) return
        var odo = v("odo"), ta = qbridge.trip_a
        if (odo > 0 && (fuelOdo0 < 0 || (fuelTripA >= 0 && ta < fuelTripA - 0.05))) {   // first run or trip A reset
            fuelOdo0 = odo; fuelTripL = 0; fuelTripS = 0; fuelSave()
        }
        if (typeof ta === "number" && isFinite(ta)) fuelTripA = ta
        if (fuelUl >= 0 && ms > fuelMs) {
            var d = ul >= fuelUl ? ul - fuelUl : ul          // shim restarted: its total began again at 0
            fuelTripL += d * 1e-6 * fuelScale
            var lph = d / (ms - fuelMs) * 3.6 * fuelScale     // µL/ms = ml/s; x3.6 = l/h
            fuelLph = fuelLph > 0 ? fuelLph * 0.6 + lph * 0.4 : lph
            if (engineRunning && ms - fuelMs < 5000) fuelTripS += (ms - fuelMs) / 1000
        }
        fuelUl = ul; fuelMs = ms
    }
    Timer {
        interval: 1000; repeat: true; running: true
        onTriggered: {
            var x = new XMLHttpRequest()
            x.onreadystatechange = function() { if (x.readyState === XMLHttpRequest.DONE && x.responseText) idRoot.fuelSample(x.responseText) }
            x.open("GET", "file:///dev/shm/fuel"); x.send()
        }
    }

    // ---- Coolant: every coolant read-out uses idRoot.coolant ------------------------------------------
    // The MCU reports coolant only with the engine running (key_status 7); ignition on / engine off it sends 0.
    // Oil ([0x19]) is live with the engine off too, but the owner wants "– –" there, like coolant.
    // Both settle for 150 ms: a value must hold past one more MCU frame (~10/s) before it shows, so a single
    // bad frame never reaches a gauge. Running: a 0 or the self-check's 1 keeps the last good value for up to 10 s.
    readonly property bool engineRunning: testMode || v("key_status") == 7 || v("rpm") > 400
    readonly property real coolantRaw: v("engin_temprature")
    // the MCU's oil value reads low against the diagnostic tool (75 shown at a true 87): add the offset to real data
    // only (0/1 = no data). Calibrate in /mnt/UDISK/PorscheUI.ini:  [temp]  oilOffset=12
    property real oilOffset: 12
    Settings { fileName: "/mnt/UDISK/PorscheUI.ini"; category: "temp"; property alias oilOffset: idRoot.oilOffset }
    readonly property real oilRaw: v("e_oil_temperature") > 1 ? v("e_oil_temperature") + oilOffset : v("e_oil_temperature")
    property real coolantSettled: 0
    property real oilSettled: 0
    onCoolantRawChanged: coolantSettle.restart()
    onOilRawChanged: oilSettle.restart()
    Timer { id: coolantSettle; interval: 150; onTriggered: idRoot.coolantSettled = idRoot.coolantRaw }
    Timer { id: oilSettle; interval: 150; onTriggered: idRoot.oilSettled = idRoot.oilRaw }
    property real coolantLast: 0
    property real oilLast: 0
    onCoolantSettledChanged: if (coolantSettled > 1) coolantLast = coolantSettled
    onOilSettledChanged: if (oilSettled > 1) oilLast = oilSettled
    Timer { running: idRoot.engineRunning && !(idRoot.coolantSettled > 1); interval: 10000; onTriggered: idRoot.coolantLast = 0 }
    Timer { running: idRoot.engineRunning && !(idRoot.oilSettled > 1); interval: 10000; onTriggered: idRoot.oilLast = 0 }
    readonly property bool coolantEstimated: false
    readonly property real coolant: !engineRunning ? 0 : (coolantSettled > 1 ? coolantSettled : coolantLast)
    readonly property real oilTemp: !engineRunning ? 0 : (oilSettled > 1 ? oilSettled : oilLast)

    // ---- Warnings: debounced conditions -> priority queue -> message slot in the tachometer + chime ----
    // Tunables (QML property names cannot start with a capital: these are REDISPLAY_RED_MS / BELT_CHIME_MAX_MS).
    readonly property int redisplayRedMs: 30000     // a dismissed red warning returns after this long if the fault is still there
    readonly property int beltChimeMaxMs: 90000     // seat-belt chime gives up after this long; the lamp keeps flashing
    readonly property int stickyTurnMs: 5000        // several red / locked messages take turns this often
    readonly property int amberShowMs: 10000        // amber / info messages leave by themselves after this long
    // Message classes, by id prefix, in priority order:
    //   r_  red, critical: stays until OK; returns after redisplayRedMs, with the gong, while the fault lasts
    //   n_  red, cannot be dismissed while the condition lasts (parking brake / door / belt while moving)
    //   a_  amber: OK (or amberShowMs) hides it until it clears and comes back, or the next ignition cycle
    //   i_  info: door open while standing
    property bool bulbCheck: false      // start-up lamp check: every Telltale lights (set by the layout's welcome sequence)
    // welcome sequence hooks (FirstTheme/MainWindows/WelcomeSequence.qml drives them, DialRing / MidDial / ArcGauge read them)
    property int ringStage: 3           // bezels with order < ringStage are lit: 0 tachometer, 1 large side dials, 2 small gauges
    property real needleSweep: 0        // 0 = needles show live values, 1 = all at full scale (shown = live + (max - live) * needleSweep)
    property bool warnArmed: false      // nothing is announced during the splash, lamp check and needle sweep
    Timer { running: !idRoot.bootlogo; interval: 3500; onTriggered: idRoot.warnArmed = true }
    // ignition off (same key states that show the idle screen) clears everything, so the next cycle announces afresh
    readonly property bool warnOn: warnArmed && !(qbridge.key_status == 0 || qbridge.key_status == 1 || qbridge.key_status == 2 || qbridge.key_status == 4)
    readonly property bool doorOpen: !!v("door_left_front") || !!v("door_right_front") || !!v("door_left_rear") || !!v("door_right_rear")
                                     || !!v("rear_tail_box") || !!v("door_hood")
    readonly property real rangeKm: v("endurance_mileage") === 0xffff ? 0 : v("endurance_mileage") / 10.0   // 0 = unknown
    readonly property int fuelStage: rangeKm <= 0 ? 0 : (rangeKm < 20 ? 2 : (rangeKm < 50 ? 1 : 0))
    onFuelStageChanged: if (fuelStage > 0) warnAgain("a_fuel", false)   // low fuel speaks up again under 50 km and under 20 km
    readonly property bool beltMoving: wBelt.out                        // WarningTelltales flashes the belt lamp on this
    property bool beltChime: false
    onBeltChimeChanged: chimeSync()
    Timer { id: beltChimeTimer; interval: idRoot.beltChimeMaxMs; onTriggered: { idRoot.beltChime = false; idRoot.chimeSync() } }

    Debounce { id: wBrake;   onDelay: 600;  offDelay: 1500; input: idRoot.warnOn && !!idRoot.v("brake_system_warning") }
    Debounce { id: wOilRed;  onDelay: 600;  offDelay: 1500; input: idRoot.warnOn && idRoot.v("engine_oil_low") === 2 }
    Debounce { id: wCoolant; onDelay: 600;  offDelay: 1500; input: idRoot.warnOn && !!idRoot.v("coolant_low_warning") }
    Debounce { id: wBat;     onDelay: 2000; offDelay: 1500; input: idRoot.warnOn && !!idRoot.v("bat_fault") && idRoot.v("rpm") > 400 }   // the lamp is normal with the engine off
    // the car lights the airbag lamp for its self-test at every ignition-on: only a lamp that stays on is a fault
    Debounce { id: wAirbag;  onDelay: 10000;  offDelay: 1500; input: idRoot.warnOn && !!idRoot.v("air_bag_warning") }
    Debounce { id: wHb;      onDelay: 500;  offDelay: 500;  input: idRoot.warnOn && !!idRoot.v("hand_brake") && idRoot.v("speed") > 0 }
    Debounce { id: wDoorMov; onDelay: 600;  offDelay: 100;  input: idRoot.warnOn && idRoot.doorOpen && idRoot.v("speed") > 5
        onOutChanged: idRoot.chimeSync() }
    // standing with a door open: the same door chime, but only for its first 5 s (loading the car stays quiet)
    property bool doorStillChime: false
    Debounce { id: wDoorStill; onDelay: 600; offDelay: 100; input: idRoot.warnOn && idRoot.doorQuiet
        onOutChanged: { idRoot.doorStillChime = out; if (out) doorStillTimer.restart(); else doorStillTimer.stop(); idRoot.chimeSync() } }
    Timer { id: doorStillTimer; interval: 5000; onTriggered: { idRoot.doorStillChime = false; idRoot.chimeSync() } }
    // belt_warning is the car's own belt lamp (it knows which seats are occupied); the per-seat fields are display only
    Debounce { id: wBelt;    onDelay: 1500; offDelay: 500;  input: idRoot.warnOn && !!idRoot.v("belt_warning") && idRoot.v("speed") > 25
        onOutChanged: { idRoot.beltChime = out; if (out) beltChimeTimer.restart(); else beltChimeTimer.stop() } }
    Debounce { id: wEngine;  onDelay: 600;  offDelay: 1500; input: idRoot.warnOn && !!idRoot.v("engine_fault") }
    Debounce { id: wAbs;     onDelay: 600;  offDelay: 1500; input: idRoot.warnOn && !!idRoot.v("abs_warning") }
    Debounce { id: wEps;     onDelay: 600;  offDelay: 1500; input: idRoot.warnOn && !!idRoot.v("eps_warning") }
    Debounce { id: wOil;     onDelay: 600;  offDelay: 1500; input: idRoot.warnOn && (idRoot.v("engine_oil_low") === 1 || idRoot.v("engine_oil_low") === 3) }
    Debounce { id: wFuel;    onDelay: 1000; offDelay: 3000; input: idRoot.warnOn && (!!idRoot.v("fuel_low_warning") || idRoot.fuelStage > 0) }
    Debounce { id: wService; onDelay: 1000; offDelay: 1500; input: idRoot.warnOn && !!idRoot.v("oil_service") }
    readonly property string warnActive: (wBrake.out ? "r_brake," : "") + (wOilRed.out ? "r_oil," : "") + (wCoolant.out ? "r_coolant," : "")
        + (wBat.out ? "r_bat," : "") + (wAirbag.out ? "r_airbag," : "")
        + (wHb.out ? "n_hb," : "") + (wBelt.out ? "n_belt," : "")
        + (wEngine.out ? "a_engine," : "") + (wAbs.out ? "a_abs," : "") + (wEps.out ? "a_eps," : "") + (wOil.out ? "a_oil," : "")
        + (wFuel.out ? "a_fuel," : "") + (wService.out ? "a_service," : "")
    onWarnActiveChanged: warnUpdate()
    property var warnSeen: ({})         // ids active right now
    property var warnAcked: ({})        // id -> time the driver dismissed it; forgotten when the fault clears
    property var warnQueue: []          // ids waiting for the message slot
    property string warnCard: ""        // id in the message slot, "" = none (the range line shows)
    function warnSticky(id) { var c = id.charAt(0); return c === "r" || c === "n" }
    function warnUpdate() {
        var act = warnActive.split(","), seen = {}, acked = {}, q = [], gong = false, ding = false
        for (var i = 0; i < act.length; i++) {
            var id = act[i]
            if (id === "") continue
            var isNew = !warnSeen[id]
            seen[id] = true
            if (warnAcked[id]) acked[id] = warnAcked[id]
            if (isNew && id.charAt(0) === "r") gong = true
            if (isNew && (id.charAt(0) === "a" || id.charAt(0) === "n")) ding = true   // amber / locked: one gong when it first appears
            if (id !== warnCard && (isNew || warnQueue.indexOf(id) >= 0)) q.push(id)    // act is in priority order, so q is too
        }
        warnSeen = seen
        warnAcked = acked
        warnQueue = q
        if (warnCard !== "" && !seen[warnCard]) warnCard = ""
        if (warnCard === "" || (gong && warnCard.charAt(0) !== "r")) warnNext()         // a new red one preempts
        if (gong || ding) chimeGong(); else chimeSync()
    }
    function warnNext() {
        var q = warnQueue.slice()
        if (warnCard !== "" && warnSticky(warnCard) && warnSeen[warnCard] && !warnAcked[warnCard]) q.push(warnCard)   // back of the line
        warnCard = q.length ? q.shift() : ""
        warnQueue = q
        if (warnCard !== "") warnHold.restart(); else warnHold.stop()
    }
    // OK on the main screen. Returns false when no message is up (OK then opens the menu as before).
    function warnAck() {
        if (warnCard === "") return false
        if (warnCard.charAt(0) === "n") return false    // locked: stays until fixed; OK goes straight to the menu
        var a = {}
        for (var k in warnAcked) a[k] = warnAcked[k]
        a[warnCard] = Date.now()
        warnAcked = a
        warnNext()
        return true
    }
    // bring an active, dismissed warning back into the slot
    function warnAgain(id, gong) {
        if (!warnSeen[id] || warnCard === id || warnQueue.indexOf(id) >= 0) return
        var a = {}, q = warnQueue.slice()
        for (var k in warnAcked) if (k !== id) a[k] = warnAcked[k]
        q.unshift(id)
        warnAcked = a
        warnQueue = q
        if (warnCard === "" || (id.charAt(0) === "r" && warnCard.charAt(0) !== "r")) warnNext()
        if (gong) chimeGong()
    }
    Timer { id: warnHold; interval: idRoot.warnSticky(idRoot.warnCard) ? idRoot.stickyTurnMs : idRoot.amberShowMs
        onTriggered: { if (idRoot.warnQueue.length > 0 || !idRoot.warnSticky(idRoot.warnCard)) idRoot.warnNext(); else warnHold.restart() } }
    Timer { running: true; repeat: true; interval: 1000     // dismissed red warnings return after redisplayRedMs
        onTriggered: {
            var now = Date.now()
            for (var k in idRoot.warnAcked)
                if (k.charAt(0) === "r" && now - idRoot.warnAcked[k] >= idRoot.redisplayRedMs) { idRoot.warnAgain(k, true); return }
        }
    }

    // ---- Chime: libporscheturn.so polls /dev/shm/chime and acts when the first byte changes --------------
    // "1" repeating warning, "0" silent, "2" one gong (red warning appears / returns), then back to the steady
    // state 300 ms later so the next red warning gongs again. Written only on change.
    // Repeating: parking brake or a door open while moving (until fixed), seat belt while moving (beltChimeMaxMs at most).
    property string chimeState: ""
    function chimeWrite(s) {
        chimeState = s
        var x = new XMLHttpRequest()
        x.open("PUT", "file:///dev/shm/chime")
        x.send(s)
    }
    function chimeSync(afterGong) {
        // door open: no message (the car figure on the left shows it), only its own, older chime while moving
        var s = (wHb.out || (wBelt.out && beltChime)) ? "1" : (wDoorMov.out || (wDoorStill.out && doorStillChime)) ? "3" : "0"
        if ((afterGong || !chimeGongTimer.running) && s !== chimeState) chimeWrite(s)
    }
    function chimeGong() { if (chimeState !== "2") chimeWrite("2"); chimeGongTimer.restart() }
    Timer { id: chimeGongTimer; interval: 300; onTriggered: idRoot.chimeSync(true) }
    Component.onCompleted: { chimeSync(true); doorQuietWrite(); coolantSettle.restart(); oilSettle.restart() }  // start-up: overwrite a stale "2" with the steady state

    property var themeName :
        [
        "./FirstTheme/MainWindows/FirstMainItems.qml",
        //"./FirstTheme/MainWindows/Test.qml",
        "./FirstTheme/MainWindows/SecondMainItems.qml",
        "./FirstTheme/MainWindows/LinkMainItems.qml",
        "./Theme3/Theme3Main.qml",
        "./Theme3/Theme3Main.qml",
        ]

    property bool img_auto_visible: false

    property bool bootlogo: true
    property bool brandlogo: true   // GTECH Calibration splash (BrandSplash.qml) plays first, then the PORSCHE splash (bootlogo)

    // ---- Typography (OEM+): ONE family, Roboto Cluster = Roboto Flex (OFL) at width 85 / opsz 24, the closest free
    // lookalike to the E3 cluster's Porsche Next, pinned to static weights with tabular digits and line metrics that
    // keep Saira/Barlow Cluster's text positions (fonts/build_roboto_cluster.py). Weights follow the photo: bold
    // numerals, medium/semibold text. Swap the face here only: children use idRoot.fontXxx as font.family.
    // Loaded relative to this file -> /mnt/UDISK/ui/fonts/. If a file is missing, or the UI language is non-Latin
    // (no CJK/Arabic/Hangul in Roboto Flex), every role falls back to the stock default font.
    FontLoader { id: fontFileMedium;   source: "fonts/RobotoClusterMedium.ttf" }
    FontLoader { id: fontFileSemiBold; source: "fonts/RobotoClusterSemiBold.ttf" }
    FontLoader { id: fontFileBold;     source: "fonts/RobotoClusterBold.ttf" }
    // language index (DialCarSettingLanguage): 2 English, 4..11 FR ES DE TR IT NL SV PL
    property bool fontLatin: qbridge.language === 2 || (qbridge.language >= 4 && qbridge.language <= 11)
    function fontPick(loader) { return (fontLatin && loader.status === FontLoader.Ready) ? loader.name : Qt.application.font.family }
    property string fontLight:    fontPick(fontFileSemiBold)  // hero numerals: clock, gear
    property string fontRegular:  fontPick(fontFileMedium)    // values, menu items, body
    property string fontMedium:   fontPick(fontFileSemiBold)  // units, labels, titles, emphasised values
    property string fontSemiBold: fontPick(fontFileBold)      // active-gear badge, range
    // dial numerals (tach scale + speed): digits only, so no language gate
    property string fontDial: fontFileBold.status === FontLoader.Ready ? fontFileBold.name : fontSemiBold
    property color  fontUnitColor: "#b9bdc8"                  // units sit one step back from their value

    color: "transparent"
    Image {
        id: bg
        anchors.fill: parent
        source: {
            if(themeIndex == 2)
                return  "qrc:/Images/FirstTheme/MainWindows/mirror_bg.png"
            else
                return  "qrc:/Images/FirstTheme/MainWindows/bg.png"
        }
    }

    Loader{
        focus: true // 关键设置，加载qml按键功能才有效
        source:{

            //return "./Theme3/Theme3Main.qml"
            if(brandlogo)
                return "BrandSplash.qml"
            if(bootlogo)
                return "idle.qml"

            if(qbridge.mcu_ota)
                return themeName[themeIndex]

            if(qbridge.show_upgrade)
                return "upgrade.qml"

            if(qbridge.key_status == 0||qbridge.key_status == 1||qbridge.key_status == 2||qbridge.key_status == 4)//to do
                return "idle.qml"

               return themeName[themeIndex]
        }

        Keys.onPressed: {
                    console.log("main key:"+event.key.toString(16))
        }

        onLoaded: console.log("Controler loader ok:")
    }

    // Test Mode caption: top right, the free mirror of the lamp row (layouts 0 and 2). Long OK with the menu closed
    // ends it (FirstMainItems / LinkMainItems). qsTranslate: the file is deployed as m.qml too, so no "main" context.
    Column {
        visible: idRoot.testMode && !idRoot.bootlogo && [0, 1, 2, 4].indexOf(qbridge.key_status) < 0 && (themeIndex === 0 || themeIndex === 2)
        x: 1476 - width / 2; y: 30
        spacing: 2
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: qsTranslate("DialMenu", "Test Mode")
            color: idRoot.isoAmber
            font.family: idRoot.fontMedium
            font.pixelSize: 22
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 2
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: qsTranslate("DialMenu", "Hold OK to end")
            color: "#8b8e96"
            font.family: idRoot.fontRegular
            font.pixelSize: 15
        }
    }



    Timer {
            id: auto_on_timer;
            interval: 5000;
            repeat: false
            running: true //是否开启定时，默认是false，当为true的时候，进入此界面就开始定时
            triggeredOnStart: false // 是否开启定时就触发onTriggered，一些特殊用户可以用来设置初始值。
            onTriggered: {
                if(!qbridge.config_auto_start)
                {
                    img_auto_visible=false
                    console.log("config_auto_start on hide")
                }
            }
    }

    Connections {
            target: qbridge
            onConfig_auto_startChanged: {
               if(!qbridge.config_auto_start)
               {
                    console.log("config_auto_start on show")
                    auto_on_timer.start()
                    img_auto_visible=true
               }
               else
               {
                   img_auto_visible=true
               }
            }
    }

}
