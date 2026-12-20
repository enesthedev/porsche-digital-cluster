import QtQuick 2.0
import QtGraphicalEffects 1.0

// One icon from oem/icons (white art on transparent), tinted to `color`, never stretched.
// Static: the overlay is cached, so it costs one small texture and no per-frame work. The art is 96 high with its
// width following the glyph (oem/gen_icons.py height fit): size a slot by height and take width = height * aspect.
Item {
    id: ic
    width: 44
    height: 44
    property string name: ""
    property color color: "#f4f5f7"
    property real loadHeight: height    // decode height; set it fixed when height itself follows aspect (no binding loop)
    readonly property bool missing: img.status === Image.Error
    readonly property real aspect: img.implicitHeight > 0 ? img.implicitWidth / img.implicitHeight : 1

    Image {
        id: img
        anchors.fill: parent
        visible: false
        smooth: true
        fillMode: Image.PreserveAspectFit
        sourceSize.height: Math.max(1, ic.loadHeight)   // scaled once on load (smooth), width by the art's own aspect
        source: ic.name === "" ? "" : "../../oem/icons/" + ic.name + ".png"
    }
    ColorOverlay {
        anchors.fill: img
        source: img
        color: ic.color
        cached: true
    }
}
