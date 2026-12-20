import QtQuick 2.0
import ".."

// Shared face of the two large side dials: opaque plain-black disc (painted once) + the open theme-colour ring (DialRing).
Canvas {
    id: face
    width: 490
    height: 490
    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        ctx.beginPath(); ctx.arc(245, 245, 239, 0, 2 * Math.PI); ctx.fillStyle = "#000000"; ctx.fill()     // plain black, opaque
    }
    DialRing { x: 245 - width / 2; y: 245 - height / 2; radius: 239; band: 3.5; glow: 0; order: 1; gapAt: 90; gapWidth: 40; fade: 40 }   // open at the bottom (OEM E3)
}
