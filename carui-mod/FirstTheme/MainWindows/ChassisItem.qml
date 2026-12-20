import QtQuick 2.0
import "../../js/qwcommon.js" as Qw

// Chassis mode, top right: [icon] MODE. Mirrors the ride-height icon on the other side of the tachometer.
Row {
    id: item1
    height: 50
    spacing: 12
    visible: qbridge.config_chassis_mode > 0 && qbridge.config_chassis_mode < modes.length   // 0 = the car sends no mode

    property var modes: [
        "",
        "COMFORT",
        "NORMAL",
        "SPORT"
    ]

    Item {      // the damper glyph sits in the middle of a 48x40 icon cell; show only that middle
        width: 18
        height: 40
        anchors.verticalCenter: parent.verticalCenter
        Image {
            x: -15
            width: 48
            height: 40
            sourceSize.width: 48
            sourceSize.height: 40
            source: "../../oem/icons/chassis.png"
            opacity: 0.85
        }
    }

    Text {
        id: mode
        height: 50
        color: "#d5d7dc"
        text: modes[qbridge.config_chassis_mode]
        font.pixelSize: 22
        font.family: idRoot.fontMedium
        font.letterSpacing: 3
        verticalAlignment: Text.AlignVCenter
    }
}
