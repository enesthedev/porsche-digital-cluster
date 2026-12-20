import QtQuick 2.12
import QtGraphicalEffects 1.0
import "../../js/qwcommon.js" as Qw

Item {
    id: midDial
    width: 653
    height: 646+50
    property int rpm: 0
    // needle follows rpmS: chases each MCU sample over ~one update period, so it glides instead of stepping
    property real rpmS: rpm
    Behavior on rpmS { NumberAnimation { duration: 140; easing.type: Easing.OutQuad } }
    property int speed: 0
    property int fuel_level: idRoot.v("fuel_level")
    // low fuel: the car's own warning bit (debounced), or the gauge under 15 % (a 0 reading = no data, not "empty")
    property bool fuelLow: fuelLowBit.out || (fuel_level > 0 && fuel_2_img(fuel_level) / 32 < 0.15)
    onFuelLowChanged: fuel_process.requestPaint()
    Debounce { id: fuelLowBit; onDelay: 1000; offDelay: 3000; input: !!idRoot.v("fuel_low_warning") }
    property string fuel_path : "../../Images/FirstTheme/MainWindows/rpm/fuel/%1.png"

    function fuel_2_img(l)
    {
        if(l>80)
            l=80;
        const m=l*0.4

        return Math.round(m)

    }

    // OEM (Cayenne E3 "classic" tach): black face, white numerals, fine white/grey ticks, red only on the
    // redline, thin silver bezel, slim white needle. Theme colour = one hairline arc around the speed readout.
    // Canvases paint once (the hub again only when the theme colour changes).
    property color themeColor: (typeof idRoot !== "undefined" && idRoot.themeColor !== undefined) ? idRoot.themeColor : "#d81b8c"
    readonly property real startAngle: 150      // screen degrees, clockwise from 3 o'clock
    readonly property real sweepAngle: 240.7    // 0..8000 rpm
    property color bandColor: (typeof idRoot !== "undefined" && idRoot.themeColor3 !== undefined) ? idRoot.themeColor3 : "#000000"
    // themeColor3 (menu "Band"): fills the whole tach ring (scale rim in to the speed disc) over the scale's sweep
    // only, so the bottom stays open; black = off (plain black face as before)
    readonly property bool bandOn: !Qt.colorEqual(bandColor, "#000000")
    onBandColorChanged: { dial_face.requestPaint(); dial_hub.requestPaint() }
    // themeColor2 (menu "Outer"): the tach's outer line follows it; a neutral light pick (stock silver, white) keeps
    // the OEM white line
    property color outerColor: (typeof idRoot !== "undefined" && idRoot.themeColor2 !== undefined) ? idRoot.themeColor2 : "#b4b7c0"
    readonly property color lineColor: outerColor.hslSaturation < 0.15 && outerColor.hslLightness > 0.6 ? "#f4f5f7" : outerColor
    onLineColorChanged: dial_face.requestPaint()
    // cold engine: the red zone starts at 3500 rpm until the oil (or, without oil data, the coolant) reaches 70 C.
    // No temperature data at all: normal redline.
    readonly property real engineTemp: (typeof idRoot === "undefined") ? 0 : (idRoot.oilTemp > 0 ? idRoot.oilTemp : idRoot.coolant)
    readonly property bool cold: engineTemp > 0 && engineTemp < 70    // ponytail: no hysteresis, temps move slowly
    onColdChanged: dial_face.requestPaint()
    onThemeColorChanged: dial_hub.requestPaint()
    onFuel_levelChanged: fuel_process.requestPaint()

    Canvas {
        id: dial_face
        width: 653
        height: 696
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cx = 327, cy = 326, d = Math.PI / 180
            var a0 = startAngle * d, sw = sweepAngle * d, a1 = a0 + sw
            function arc(r, w, style, s, e) {
                ctx.beginPath(); ctx.arc(cx, cy, r, s, e, false)
                ctx.lineWidth = w; ctx.strokeStyle = style; ctx.stroke()
            }
            // no background (owner): the face is plain screen black, still opaque so the side dials tucked behind
            // it stay hidden. The tach is drawn by its lines only.
            ctx.beginPath(); ctx.arc(cx, cy, 321, 0, 2 * Math.PI); ctx.fillStyle = "#000000"; ctx.fill()
            var on = midDial.bandOn, b = midDial.bandColor, lc = midDial.lineColor
            function rgb(c, k) { return "rgb(" + Math.round(c.r * k * 255) + "," + Math.round(c.g * k * 255) + "," + Math.round(c.b * k * 255) + ")" }
            // the fill and the outer line run past 0 and 8 (ext: solid, so both numerals sit fully on the fill, then
            // fade: dissolving to black like the other rings' open ends); the scale itself stays on a0..a1
            var ext = 8 * d, fade = 6 * d, b0 = a0 - ext - fade, b1 = a1 + ext + fade
            function band() { ctx.beginPath(); ctx.arc(cx, cy, 311, b0, b1, false); ctx.arc(cx, cy, 200, b1, b0, true); ctx.closePath() }
            if (on) {
                // matte tint, strongest at the speed disc and easing out to a faint wash under the outer line (over
                // black, k = opacity). Bright picks (white, yellow) are held to the same luminance as the dark ones so
                // the white numerals keep their contrast. One paint per colour change.
                var lum = 0.2126 * b.r + 0.7152 * b.g + 0.0722 * b.b, ks = Math.min(1, Math.sqrt(0.4 / Math.max(lum, 0.01)))
                var rg = ctx.createRadialGradient(cx, cy, 200, cx, cy, 311)
                for (var q = 0; q <= 10; q++) rg.addColorStop(q / 10, rgb(b, ks * (0.1 + 0.55 * Math.pow(1 - q / 10, 2))))
                band(); ctx.fillStyle = rg; ctx.fill()
                // the lower flanks sink a little (no highlight: matte, not glossy)
                var lit = ctx.createLinearGradient(0, cy, 0, cy + 180)
                lit.addColorStop(0, "rgba(0,0,0,0)"); lit.addColorStop(1, "rgba(0,0,0,0.3)")
                band(); ctx.fillStyle = lit; ctx.fill()
            }
            // scale track: segments, 4 per 1000 rpm, with thin gaps, in a 12 px band inside the outer line.
            // Black face: dark grey, red zone red. Coloured band: recessed (darkened) slots; red zone red, or white when
            // the band itself is red (hue within ~20 deg of red) so the redline still stands out.
            var reddish = b.hslSaturation > 0.4 && (b.hslHue < 0.06 || b.hslHue > 0.94)
            var trk = on ? "rgba(0,0,0,0.4)" : "#3b3d44", hot = on && reddish ? "#ffffff" : (on ? "#ff2d1f" : "#e8402f")
            var seg = sw / 32, gap = 0.9 * d
            var redSeg = midDial.cold ? 14 : 27
            for (var s2 = 0; s2 < 32; s2++)     // the red zone is the same blocks in red, from 6750 (3500 while cold)
                arc(303, 12, s2 >= redSeg ? hot : trk, a0 + s2 * seg + gap / 2, a0 + (s2 + 1) * seg - gap / 2)
            // the tach's one outer line, in the outer theme colour (white for the stock silver / white), lit from above
            // like the side bezels; along the scale only, closed at 0 and 8 by short inward end caps
            if (on) arc(308, 2.5, "rgba(0,0,0,0.6)", b0, b1)     // a dark seam so the line sits apart from the band
            var lg = ctx.createLinearGradient(0, cy - 313, 0, cy + 160)
            lg.addColorStop(0, Qt.lighter(lc, 1.2)); lg.addColorStop(0.5, lc); lg.addColorStop(1, Qt.darker(lc, 1.3))
            arc(311, 4, lg, b0, b1)
            // both ends (fill + line) dissolve to black: smoothstep along the tangent, one gradient fill per end
            for (var e2 = 0; e2 < 2; e2++) {
                var sg = e2 ? 1 : -1, ae = e2 ? a1 : a0, f0 = ae + sg * ext, f1 = ae + sg * (ext + fade)
                var fg = ctx.createLinearGradient(cx + 255 * Math.cos(f0), cy + 255 * Math.sin(f0), cx + 255 * Math.cos(f1), cy + 255 * Math.sin(f1))
                for (var u = 0; u <= 8; u++) fg.addColorStop(u / 8, "rgba(0,0,0," + ((u / 8) * (u / 8) * (3 - u / 4)).toFixed(3) + ")")
                ctx.beginPath()
                ctx.arc(cx, cy, 316, f0 - sg * 2 * d, f1 + sg * 3 * d, !e2); ctx.arc(cx, cy, 196, f1 + sg * 3 * d, f0 - sg * 2 * d, !!e2)
                ctx.closePath(); ctx.fillStyle = fg; ctx.fill()
            }
            // a short white major tick across the track at every 1000
            for (var i = 0; i <= 8; i++) {
                var a = a0 + sw * i / 8
                ctx.beginPath()
                ctx.moveTo(cx + 297 * Math.cos(a), cy + 297 * Math.sin(a))
                ctx.lineTo(cx + 310 * Math.cos(a), cy + 310 * Math.sin(a))
                ctx.lineWidth = 3; ctx.strokeStyle = "#ffffff"; ctx.stroke()
            }
        }
    }

    // bezel: theme-colour ring (idRoot.themeColor2) with an inward glow; its own item so the welcome sequence can light it

    Repeater {
        model: 9
        Text {
            font.family: idRoot.fontDial
            property real a: (startAngle + index * sweepAngle / 8) * Math.PI / 180
            x: 327 + 250 * Math.cos(a) - width / 2
            y: 326 + 250 * Math.sin(a) - height / 2
            z: 1    // over the faint needle shaft
            width: 60
            height: 60
            color: "#ffffff"       // OEM: 7 and 8 stay white, the red lives on the scale band
            text: index
            font.pixelSize: 48
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    // needle: a rotated Item, no per-frame repaint (the bar repaints only when the accent colour changes).
    // Accent colour (idRoot.themeColor; white if the accent is too dark to read).
    readonly property color needleColor: (typeof idRoot !== "undefined" && idRoot.lum(themeColor) < 0.03) ? "#f4f5f7" : themeColor
    onNeedleColorChanged: needle_blade.requestPaint()
    Item {
        id: rpm_arrow
        x: 327
        y: 326
        z: 2
        // idRoot.needleSweep (welcome sequence): 0 = live rpm, 1 = full scale
        rotation: startAngle + rpmS*240.7/8000 + (sweepAngle - rpmS*240.7/8000) * idRoot.needleSweep
        Canvas {
            id: needle_blade
            // tapered accent blade from the disc rim (r 203) to the outer scale line (r 314), white-hot tip over the
            // tick band (reads on grey, red and white blocks alike: no red-zone repaint). Tip kept ~4.4 px wide so it
            // holds up next to the bold numerals. Repainted only when the accent colour changes. Local px = r - 200.
            x: 200; y: -7; width: 116; height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var c = midDial.needleColor
                function rgba(a) { return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")" }
                var g = ctx.createLinearGradient(0, 0, 116, 0)
                g.addColorStop(0.026, rgba(0.55))   // r 203, root
                g.addColorStop(0.19, rgba(1))       // r 222
                g.addColorStop(0.741, rgba(1))      // r 286, accent ends
                g.addColorStop(0.836, "#ffffff")    // r 297, white-hot tip (tick band)
                g.addColorStop(1, "#ffffff")
                ctx.beginPath()
                ctx.moveTo(3, 2.5); ctx.lineTo(96, 3.8); ctx.lineTo(111, 4.8); ctx.lineTo(114, 7)
                ctx.lineTo(111, 9.2); ctx.lineTo(96, 10.2); ctx.lineTo(3, 11.5)
                ctx.closePath(); ctx.fillStyle = g; ctx.fill()
                ctx.lineWidth = 1; ctx.strokeStyle = "rgba(0,0,0,0.59)"; ctx.stroke()
            }
        }
    }

    // speed disc: rim line only, theme-colour hairline over the top
    Canvas {
        id: dial_hub
        x: 327 - 215
        y: 326 - 215
        width: 430
        height: 430
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var c = midDial.themeColor
            function rgba(a) { return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")" }
            // no fill (the screen black shows through): a grey rim line, in themeColor3 when the menu sets one. Open at
            // the bottom like the other rings: solid down to 10 deg below the horizontal, then a smoothstep fade to
            // nothing by 35 deg, so the lower 110 deg (the fuel read-out's space) is empty. Painted in short arcs once
            // per colour change, no per-frame work.
            var rc = Qt.colorEqual(midDial.bandColor, "#000000") ? Qt.rgba(0x4a / 255, 0x4c / 255, 0x53 / 255, 1) : Qt.lighter(midDial.bandColor, 1.25)   // a slightly lighter edge where the filled band meets the black disc
            function rim(a) { return "rgba(" + Math.round(rc.r * 255) + "," + Math.round(rc.g * 255) + "," + Math.round(rc.b * 255) + "," + a + ")" }
            var dg = Math.PI / 180
            ctx.lineWidth = 3
            ctx.beginPath(); ctx.arc(215, 215, 200, (180 - 10) * dg, (360 + 10) * dg, false)     // upper part, solid
            ctx.strokeStyle = rim(1); ctx.stroke()
            for (var st = 0; st < 25; st++) {       // 10 -> 35 deg below the horizontal on each side, smoothstep fade
                var u = (st + 0.5) / 25, al = 1 - u * u * (3 - 2 * u)
                ctx.strokeStyle = rim(al.toFixed(3))
                ctx.beginPath(); ctx.arc(215, 215, 200, (10 + st) * dg, (11 + st) * dg + 0.004, false); ctx.stroke()
                ctx.beginPath(); ctx.arc(215, 215, 200, (170 - st - 1) * dg - 0.004, (170 - st) * dg, false); ctx.stroke()
            }
            var g = ctx.createLinearGradient(35, 0, 395, 0)
            g.addColorStop(0, rgba(0)); g.addColorStop(0.5, rgba(1)); g.addColorStop(1, rgba(0))
            ctx.beginPath(); ctx.arc(215, 215, 200, 205 * Math.PI / 180, 335 * Math.PI / 180, false)
            ctx.lineWidth = 2.5; ctx.strokeStyle = g; ctx.stroke()
        }
    }

    // fuel bar in the bottom opening, OEM style: a thick solid arc from "0" to "1" over a dim track, red in reserve
    // or on the car's low-fuel bit; repaints only when the level changes
    Canvas {
        id: fuel_process
        x: 127
        y: 520
        width: 400
        height: 130
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            // OEM E3: a 70 deg band on the scale radius across the tach's open bottom, squared ends; dim track with a
            // lighter end block before "1", solid white fill (red in reserve)
            var d = Math.PI / 180, f = Math.min(1, fuel_2_img(fuel_level) / 32)
            function seg(from, to, style) {
                ctx.beginPath(); ctx.arc(200, -194, 303, (125 - 70 * from) * d, (125 - 70 * to) * d, true)
                ctx.strokeStyle = style; ctx.stroke()
            }
            ctx.lineWidth = 15
            ctx.lineCap = "butt"
            seg(0, 0.955, "#2a2c31")
            seg(0.965, 1, "#6a6d75")
            if (f > 0) seg(0, f, midDial.fuelLow ? "#ff3b30" : "#f4f5f7")
        }
    }

    // range just above the fuel band, in the speed disc's faded-out bottom (OEM E3 fuel_ref): solid pump, bold value,
    // unit in the same weight. Row bottom 600 keeps clear of the band's inner edge (y 621 centre, ~607 at the row ends).
    Row {
        y: 562
        height: 38
        spacing: 10
        anchors.horizontalCenter: dial_face.horizontalCenter
        Icon {
            id: image_fuel_tank
            height: 30                  // tight PNG: height = ink
            width: Math.round(height * aspect)
            anchors.verticalCenter: parent.verticalCenter
            name: "fuel"
            color: midDial.fuelLow ? idRoot.isoRed : idRoot.centerText
        }
        Text {
            id: text_range
            height: 38
            color: midDial.fuelLow ? idRoot.isoRed : idRoot.centerText
            text: Qw.show_endurance_mileage()
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 32
            font.family: idRoot.fontSemiBold
        }
        Text {
            anchors.baseline: text_range.baseline
            color: text_range.color
            text: Qw.get_lenth_unit()
            font.pixelSize: 25
            font.family: idRoot.fontSemiBold
        }
    }

    Repeater {      // fuel scale ends
        model: ["0", "1"]
        Text {
            property real a: (index ? 51 : 129) * Math.PI / 180     // just past the band ends
            x: 327 + 303 * Math.cos(a) - width / 2
            y: 326 + 303 * Math.sin(a) - height / 2
            width: 28
            height: 24
            color: "#8b8e96"
            text: modelData
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 20
            font.family: idRoot.fontMedium
        }
    }

    Text {
        id: text_speed
        x: 177
        y: 240
        z:2
        width: 300
        height: 130
        color: idRoot.centerText        // follows the centre fill (idRoot.onColor)
        text:  Qw.lenth_unit_process(speed).toFixed(0)
        font.pixelSize: 144
        font.family: idRoot.fontDial
        font.letterSpacing: -3
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        // a warning card takes the centre: the big read-out steps aside for the compact speed line below
        opacity: idRoot.warnCard === "" ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    Text {
        id: text_speed_unit
        opacity: text_speed.opacity
        visible: opacity > 0
        x: 267
        y: 372
        width: 120
        height: 32
        color: idRoot.centerMuted
        text: Qw.get_speed_unit()
        font.pixelSize: 26
        font.family: idRoot.fontMedium
        font.letterSpacing: 0.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // warning card in the centre of the tachometer (OK dismisses it), the speed kept as one compact line under it
    WarningMessage { x: 327 - width / 2; y: 186 }    // icon 160..264, text to 340, hairline 348

    Row {       // compact speed under the card (the cruise line follows 52 px lower, both well clear of the disc edge)
        y: 372
        height: 40
        spacing: 6
        anchors.horizontalCenter: dial_face.horizontalCenter
        opacity: 1 - text_speed.opacity
        visible: opacity > 0
        Text {
            id: text_speed_small
            height: 40
            color: idRoot.centerText
            text: text_speed.text
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 40
            font.family: idRoot.fontDial
        }
        Text {
            anchors.baseline: text_speed_small.baseline
            color: idRoot.centerMuted
            text: Qw.get_speed_unit()
            font.pixelSize: 21
            font.family: idRoot.fontMedium
        }
    }

    Text {      // scale legend, as on the analogue tachometer
        visible: idRoot.warnCard === ""
        x: 227
        y: 462
        width: 200
        height: 22
        color: idRoot.centerMuted
        opacity: 0.6
        text: "1/min x 1000"
        font.pixelSize: 17
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // cruise control: the cruise glyph beside the set speed and its unit ("[glyph] 90 km/h"). Glyph green and the
    // value white = controlling, both grey = set but standing by. Status (vendor CruiseItem): 0 = set, not engaged;
    // 1 = off; 2/3 = engaged; 4 = engaged without a set speed to show (glyph only). A 0 status with no set speed is
    // "no data" and shows nothing. It sits above the big speed; while a warning card holds the centre it moves under
    // the compact speed line.
    Row {
        id: img_cruise
        readonly property bool compact: idRoot.warnCard !== ""      // under the card: below the speed line
        y: compact ? 424 : 184
        height: 34
        spacing: 8
        anchors.horizontalCenter: dial_face.horizontalCenter
        property int status: idRoot.v("config_cruise_status")
        property int setSpeed: idRoot.v("config_cruise_speed")
        readonly property bool on: status >= 2
        visible: on || (status === 0 && setSpeed > 0)
        Icon {
            height: 29
            width: Math.round(height * aspect)
            anchors.verticalCenter: parent.verticalCenter
            name: "cruise"
            color: img_cruise.on ? idRoot.isoGreen : idRoot.centerMuted
        }
        Text {
            id: text_cruise
            visible: img_cruise.setSpeed > 0 && img_cruise.status !== 4
            height: img_cruise.height
            color: img_cruise.on ? idRoot.centerText : idRoot.centerMuted
            text: Qw.lenth_unit_process(img_cruise.setSpeed).toFixed(0)
            font.pixelSize: 26
            font.family: idRoot.fontMedium
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            visible: text_cruise.visible
            anchors.baseline: text_cruise.baseline
            color: idRoot.centerMuted
            text: Qw.get_speed_unit()
            font.pixelSize: 17
            font.family: idRoot.fontMedium
        }
    }

//    Text {
//        id: text_set
//        x: 277
//        y: 190
//        width: 100
//        height: 37
//        color: "#8191ce"
//        text: "SET"
//        font.bold: true
//        //text: "OFF"
//        font.pixelSize: 25
//        horizontalAlignment: Text.AlignHCenter
//        verticalAlignment: Text.AlignVCenter
//    }


//    Text {
//        id: text_set_val
//        x: 278
//        y: 219
//        width: 100
//        height: 37
//        color: "#8191ce"
//        text: Qw.get_config_cruise_speed_str()
//        font.pixelSize: 25
//        horizontalAlignment: Text.AlignHCenter
//        verticalAlignment: Text.AlignVCenter
//        font.bold: true
//    }
}



/*##^##
Designer {
    D{i:0;formeditorColor:"#000000";formeditorZoom:0.75}D{i:2;locked:true}D{i:1;locked:true}
}
##^##*/
