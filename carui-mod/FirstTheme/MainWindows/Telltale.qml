import QtQuick 2.0

// One telltale: white art from oem/icons tinted to its ISO 2575 colour. The PNGs are cropped to the ink, so HEIGHT is
// the on-screen ink height. Every telltale in a row shares one height set by its role (the only place telltale sizes
// live): footer telltales ("critical" and "warn") 38, "info" (exterior lights, top row) 34. The width follows the
// glyph, so Rows space by real width. A caller may set height itself (turn arrows, PARK 38; park lamp 30 and oil 28,
// the two exceptions, gen_icons SMALL thickens their stroke to match).
// All of them light together during the start-up lamp check (idRoot.bulbCheck).
// delay: 0 = follow the signal as-is (turn signals, which the car already flashes).
Item {
    id: tt
    property string role: "warn"
    height: role === "info" ? 28 : 38
    width: Math.round(height * art.aspect)
    y: parent ? (parent.height - height) / 2 : 0     // centred in a Row of mixed roles; free-standing uses set y
    property alias active: deb.input
    property alias shown: deb.out
    property int delay: 300
    property alias icon: art.name
    property alias color: art.color
    property bool flash: false          // blink at 1 Hz while lit (seat belt unfastened on the move)
    property bool dim: false
    Timer { running: tt.flash && deb.out; repeat: true; interval: 500; onTriggered: tt.dim = !tt.dim; onRunningChanged: tt.dim = false }

    Debounce { id: deb; onDelay: tt.delay; offDelay: tt.delay }

    Icon {
        id: art
        anchors.fill: parent
        opacity: (deb.out || idRoot.bulbCheck) ? ((tt.flash && tt.dim) ? 0.2 : 1) : 0
        visible: opacity > 0
        Behavior on opacity { enabled: tt.delay > 0 && !tt.flash; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }
}
