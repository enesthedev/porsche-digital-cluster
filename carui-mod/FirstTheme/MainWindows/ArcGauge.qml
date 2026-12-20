import QtQuick 2.0
import "../../js/qwcommon.js" as Qw

// Small outer gauge (oil temperature on the left, coolant on the right), OEM E3 temperature-gauge style: just inside
// the ring's outer line, a dark track band along the outer side (~100 deg) with a short light-blue block at the cold
// end and a red block at the hot end; the reading is a needle (the tach's blade, scaled down) gliding to each sample.
// Red state (alert or in the red zone): the needle and the value turn red. With no data the needle parks, dimmed, at
// the cold end and the value reads "– –". The read-out (icon above, bold value) sits in the visible crescent; the large
// side dial covers the inner part. Only the fuel gauge (MidDial) is a fill.
Item {
    id: gauge
    width: 377
    height: 374
    property real cx: 198               // dial centre
    property real cy: 187
    property int side: -1               // -1: left gauge, 1: right gauge
    property real value: 0
    property real from: 0
    property real to: 100
    property bool valid: true           // false: no data -> "– –", needle parked at the low end
    property bool estimated: false      // value is a stand-in, not a measurement: the read-out is dimmed
    property real redFrom: to           // red zone, in value units (redFrom <= redTo)
    property real redTo: to
    property bool alert: false          // forces the red state (e.g. a warning bit from the car)
    property string valueText: ""
    property string unitText: ""
    property url icon
    property url iconRed: icon
    property url subIcon                // second read-out under the value (hidden while subText is empty)
    property string subText: ""

    readonly property real half: 50     // the scale spans +/- 50 deg about the horizontal, low end at the bottom
    readonly property real rTrack: 167  // track centre line: 11 px band just inside the ring (r 179, 3.5 px line)
    readonly property real clamped: Math.max(from, Math.min(to, value))
    // scale: linear, or a piecewise curve [[value, fraction], ...] (ascending) so a gauge can compress a band
    property var curve: []
    property bool showValue: true       // false: no number, the needle alone tells the story (OEM style)
    function pos(v) {
        var c = curve
        if (!c || c.length < 2) return (v - from) / (to - from)
        if (v <= c[0][0]) return c[0][1]
        for (var i = 1; i < c.length; i++)
            if (v <= c[i][0]) return c[i - 1][1] + (v - c[i - 1][0]) / (c[i][0] - c[i - 1][0]) * (c[i][1] - c[i - 1][1])
        return c[c.length - 1][1]
    }
    readonly property real frac: valid ? pos(clamped) : 0
    readonly property bool red: valid && (alert || (clamped >= redFrom && clamped <= redTo))
    readonly property real textX: cx + side * 60            // centre line of the read-outs: clear of the track numerals, balanced in the crescent

    // the white tick values (every 20 deg C, none on the blue / red end blocks); the canvas draws a tick for each
    property var ticks: {
        var out = []
        for (var v = Math.ceil(from / 20) * 20; v <= to; v += 20) {
            var f = pos(v)
            if (f >= 1 / 12 + 0.01 && f <= 11 / 12 - 0.01) out.push(v)
        }
        return out
    }
    property var labels: ticks          // the values that also get a numeral (a gauge may label only a few ticks)
    readonly property real rLabel: 146  // numeral centres: just inside the track (inner edge r 161.5)

    function ang(f) { return side < 0 ? 180 + (f - 0.5) * 2 * half : -(f - 0.5) * 2 * half }   // screen degrees

    Canvas {    // face, track and its end blocks: painted once
        id: face
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cx = gauge.cx, cy = gauge.cy, d = Math.PI / 180, r = gauge.rTrack, ccw = gauge.side > 0
            // plain black face (OEM E3: no discs, only lines), opaque so what it covers stays hidden
            ctx.beginPath(); ctx.arc(cx, cy, 179, 0, 2 * Math.PI); ctx.fillStyle = "#000000"; ctx.fill()
            function band(f0, f1, style) {
                ctx.beginPath(); ctx.arc(cx, cy, r, gauge.ang(f0) * d, gauge.ang(f1) * d, ccw)
                ctx.strokeStyle = style; ctx.stroke()
            }
            ctx.lineWidth = 11; ctx.lineCap = "butt"
            band(0, 1, "#2e3035")
            band(0, 1 / 12, "#5ab4ff")          // cold end
            band(11 / 12, 1, "#ff3b30")         // hot end
            // white ticks across the track like the tach's (OEM E3 gauge: sparse white marks, no minors), every
            // 20 deg C, none on the blue / red end blocks. Static colours: painted once, no repaint.
            for (var i = 0; i < gauge.ticks.length; i++) {
                var a = gauge.ang(gauge.pos(gauge.ticks[i])) * d
                ctx.beginPath()
                ctx.moveTo(cx + (r - 5.5) * Math.cos(a), cy + (r - 5.5) * Math.sin(a))
                ctx.lineTo(cx + (r + 5.5) * Math.cos(a), cy + (r + 5.5) * Math.sin(a))
                ctx.lineWidth = 3; ctx.strokeStyle = "#ffffff"; ctx.stroke()
            }
        }
    }

    // tick numerals (OEM E3 style: small muted figures just inside the track), in the display unit. Static text.
    Repeater {
        model: gauge.labels
        Text {
            readonly property real a: gauge.ang(gauge.pos(modelData)) * Math.PI / 180
            x: Math.round(gauge.cx + gauge.rLabel * Math.cos(a) - width / 2)
            y: Math.round(gauge.cy + gauge.rLabel * Math.sin(a) - height / 2)
            text: "" + Qw.temprature_unit_process(modelData)
            color: idRoot.fontUnitColor
            font.pixelSize: 19
            font.family: idRoot.fontRegular
        }
    }

    // thin open ring (OEM E3): open low on the outer side, past the scale's low end, fading out on both sides
    DialRing { x: gauge.cx - width / 2; y: gauge.cy - height / 2; radius: 179; band: 3.5; glow: 0; order: 2
               gapAt: gauge.side < 0 ? 100 : 80; gapWidth: 24; fade: 34 }

    // needle: the tach's tapered blade (MidDial) scaled down, on a rotated item. Accent body (white if the accent is too
    // dark), red in the red state, white-hot tip over the track. The canvas repaints only when that colour flips.
    readonly property color needleColor: red ? "#ff3b30" : (idRoot.lum(idRoot.themeColor) < 0.03 ? "#f4f5f7" : idRoot.themeColor)
    onNeedleColorChanged: needle_bar.requestPaint()
    Item {
        x: gauge.cx
        y: gauge.cy
        // no data: parked at the cold stop at full brightness, like a real gauge at rest (the value reads "– –")
        // inset 2.5 deg at both stops so the blade sits fully on the track, not half off its end
        rotation: gauge.ang(0.025 + 0.95 * (gauge.frac + (1 - gauge.frac) * idRoot.needleSweep))
        Behavior on rotation { enabled: idRoot.needleSweep === 0; NumberAnimation { duration: 400; easing.type: Easing.OutQuad } }
        Canvas {
            id: needle_bar
            x: 126; y: -6; width: 54; height: 12     // local px = r - 126: blade r 128..178, white tip over the track from r 162
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var c = gauge.needleColor
                function rgba(a) { return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")" }
                var g = ctx.createLinearGradient(0, 0, 54, 0)
                g.addColorStop(0.04, rgba(0.55)); g.addColorStop(0.2, rgba(1))
                g.addColorStop(0.59, rgba(1)); g.addColorStop(0.66, "#ffffff"); g.addColorStop(1, "#ffffff")
                ctx.beginPath()
                ctx.moveTo(2, 2.5); ctx.lineTo(44, 3.8); ctx.lineTo(50, 4.5); ctx.lineTo(52, 6)
                ctx.lineTo(50, 7.5); ctx.lineTo(44, 8.2); ctx.lineTo(2, 9.5)
                ctx.closePath(); ctx.fillStyle = g; ctx.fill()
                ctx.lineWidth = 1; ctx.strokeStyle = "rgba(0,0,0,0.65)"; ctx.stroke()
            }
        }
    }

    // read-out, one axis (textX), centred on the dial's horizontal: small glyph above, the value as the hero with a
    // smaller grey unit, a quiet secondary line below (left gauge: battery voltage). Wide gaps keep it clear of the numerals.
    Image {     // gauge glyph, 28 high (tight PNG = ink, centre cy - 46): identifies the gauge without competing with the value
        x: gauge.textX - width / 2
        // no value: the glyph is centred on the dial's horizontal (the sub line sits below it)
        y: gauge.showValue ? gauge.cy - 60 : gauge.cy - height / 2
        width: 70
        height: 35
        sourceSize.height: 70
        fillMode: Image.PreserveAspectFit
        opacity: gauge.red ? 1 : 0.8
        source: gauge.red ? gauge.iconRed : gauge.icon
    }

    Row {
        visible: gauge.showValue
        x: gauge.textX - width / 2
        y: gauge.cy - 21
        height: 42
        spacing: 4
        Text {
            id: text_value
            height: 42
            opacity: gauge.estimated ? 0.5 : 1
            color: gauge.red ? "#ff3b30" : "#ffffff"
            text: gauge.valid ? gauge.valueText : "– –"
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 40
            font.family: idRoot.fontDial
        }
        Text {
            visible: gauge.valid
            anchors.baseline: text_value.baseline
            color: gauge.red ? "#ff3b30" : idRoot.fontUnitColor
            text: gauge.unitText
            font.pixelSize: 20
            font.family: idRoot.fontMedium
        }
    }

    Row {
        visible: gauge.subText !== ""
        x: gauge.textX - width / 2
        y: gauge.showValue ? gauge.cy + 38 : gauge.cy + 34
        height: 20
        spacing: 6
        Image {     // the battery telltale glyph, small and dim: a label for the number, not a lamp
            height: 12
            width: implicitHeight > 0 ? Math.round(12 * implicitWidth / implicitHeight) : 14
            sourceSize.height: 24
            fillMode: Image.PreserveAspectFit
            anchors.verticalCenter: parent.verticalCenter
            opacity: 0.55
            source: gauge.subIcon
        }
        Text {
            height: 20
            color: idRoot.fontUnitColor
            text: gauge.subText
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 19
            font.family: idRoot.fontRegular
        }
    }
}
