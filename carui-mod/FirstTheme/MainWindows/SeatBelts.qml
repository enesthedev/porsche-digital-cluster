import QtQuick 2.0

// Per-seat belt status, as on current Porsche clusters: one ISO belt figure (telltale size) per seat, laid out like the
// seats. Front pair only: the 955 has no rear belt sensors (owner, 2026-12-21). belt_xx: 1 = fastened (green), 2 = unfastened (red),
// 0 / undefined = no data or empty seat (hidden, its place kept). Shown while the belt lamp is on, any belt reads
// unfastened, or the start-up lamp check runs (idRoot.bulbCheck, which lights every seat).
Item {
    id: belts
    property int size: 36           // one figure (glyph height = ink, tight PNG); slots are square; the block is 2 wide, 1 high
    property bool always: false     // a caller that wants it unconditionally
    readonly property int pitch: size + 12  // the belt glyph is ~0.77 as wide as high, so slots leave a clear gap
    width: pitch + size
    height: size
    // no per-seat data at all: the driver figure carries the car's belt bit, so the warning never goes unseen
    readonly property bool noData: !(idRoot.v("belt_fl") > 0 || idRoot.v("belt_fr") > 0)
    property bool blinkDim: false       // unfastened figures blink at 1 Hz while moving (idRoot.beltMoving)
    Timer { interval: 500; repeat: true; running: idRoot.beltMoving && belts.visible; onTriggered: belts.blinkDim = !belts.blinkDim
            onRunningChanged: if (!running) belts.blinkDim = false }
    readonly property var seats: [
        { c: 0, r: 0, s: (belts.noData && !!idRoot.v("belt_warning")) ? 2 : idRoot.v("belt_fl") }, { c: 1, r: 0, s: idRoot.v("belt_fr") }
    ]
    visible: always || idRoot.bulbCheck || !!idRoot.v("belt_warning") || idRoot.v("belt_fl") === 2 || idRoot.v("belt_fr") === 2

    Repeater {
        model: belts.seats
        Icon {
            x: modelData.c * belts.pitch
            y: modelData.r * (belts.height - belts.size)
            width: belts.size
            height: belts.size
            name: "belt"
            visible: idRoot.bulbCheck || modelData.s === 1 || modelData.s === 2
            color: modelData.s === 1 ? idRoot.isoGreen : idRoot.isoRed
            opacity: (modelData.s === 2 && belts.blinkDim) ? 0.2 : 1
        }
    }
}
