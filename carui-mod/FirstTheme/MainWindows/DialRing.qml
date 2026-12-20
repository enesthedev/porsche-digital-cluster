import QtQuick 2.0

// Bezel of a round dial: a ring in the outer theme colour (idRoot.themeColor2), lit from above, with an optional
// glow falling inward. OEM E3 composition: a ring may be OPEN (gapWidth > 0): it stops around gapAt and fades out
// over `fade` degrees on each side, so the space under and between the dials can carry telltales. Painted once and again only when the colour changes. The welcome sequence lights the rings
// one after another (idRoot.ringStage) with plain item opacity, so nothing repaints per frame.
Canvas {
    id: ring
    property real radius: 239       // outer edge of the dial
    property real band: 2.5         // bezel width
    property real glow: 24          // how far the glow reaches inward
    property int order: 0           // light-up order: 0 tachometer, 1 large side dials, 2 small gauges
    property real gapAt: 90         // centre of the opening, screen degrees clockwise from 3 o'clock (90 = bottom)
    property real gapWidth: 0       // fully open span in degrees; 0 = closed ring
    property real fade: 30          // degrees over which the stroke fades out on each side of the opening
    property color ringColor: (typeof idRoot !== "undefined" && idRoot.themeColor2 !== undefined) ? idRoot.themeColor2 : "#b4b7c0"
    // glow strength follows the colour's luminance: light colours (white, yellow) would bloom, dark ones need a little more
    readonly property real glowPeak: Math.max(0.15, Math.min(0.42, 0.42 - 0.27 * idRoot.lum(ringColor)))
    width: 2 * radius + 2
    height: width
    onRingColorChanged: requestPaint()
    states: State {
        name: "dark"
        when: idRoot.ringStage <= ring.order
        PropertyChanges { target: ring; opacity: 0 }
    }
    transitions: Transition {
        from: "dark"
        NumberAnimation { property: "opacity"; duration: 450; easing.type: Easing.OutCubic }
    }
    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        var c = width / 2, rc = ringColor, p = glowPeak
        var rgb = "rgba(" + Math.round(rc.r * 255) + "," + Math.round(rc.g * 255) + "," + Math.round(rc.b * 255) + ","
        var d = Math.PI / 180
        // the drawn span: the whole circle, or from one edge of the opening round to the other
        var s0 = gapWidth > 0 ? (gapAt + gapWidth / 2) : 0, s1 = gapWidth > 0 ? (gapAt + 360 - gapWidth / 2) : 360
        var f = gapWidth > 0 ? Math.min(fade, (s1 - s0) / 2) : 0
        // stroke one band over the span; the faded ends go in short steps of falling opacity (painted once)
        function strokeSpan(r, w, style) {
            ctx.lineWidth = w; ctx.strokeStyle = style
            ctx.globalAlpha = 1
            ctx.beginPath(); ctx.arc(c, c, r, (s0 + f) * d, (s1 - f) * d, false); ctx.stroke()
            var n = Math.ceil(f / 1.5)
            for (var i = 0; i < n; i++) {
                ctx.globalAlpha = (i + 0.5) / n
                ctx.beginPath(); ctx.arc(c, c, r, (s0 + f * i / n) * d, (s0 + f * (i + 1) / n + 0.2) * d, false); ctx.stroke()
                ctx.beginPath(); ctx.arc(c, c, r, (s1 - f * (i + 1) / n - 0.2) * d, (s1 - f * i / n) * d, false); ctx.stroke()
            }
            ctx.globalAlpha = 1
        }
        if (glow > 0) {
            var g = ctx.createRadialGradient(c, c, radius - glow, c, c, radius)
            g.addColorStop(0, rgb + "0)"); g.addColorStop(0.6, rgb + (p * 0.23).toFixed(3) + ")"); g.addColorStop(1, rgb + p.toFixed(3) + ")")
            strokeSpan(radius - glow / 2, glow, g)
        }
        var b = ctx.createLinearGradient(0, c - radius, 0, c + radius)
        b.addColorStop(0, Qt.lighter(rc, 1.25)); b.addColorStop(0.5, rc); b.addColorStop(1, Qt.darker(rc, 1.6))
        strokeSpan(radius - ring.band / 2, ring.band, b)
    }
}
