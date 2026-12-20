import QtQuick 2.0
import "../../js/qwcommon.js" as Qw

// Outside temperature: [snow] value unit, sized to its content so it can be anchored by its right edge.
Row {
    id: item1
    height: 40
    spacing: 5

    Item {      // frost warning below 5 degrees
        width: 22
        height: 40
        visible: qbridge.ambient_temprature < 5
        Image {
            x: -5
            y: 6
            width: 32
            height: 27
            sourceSize.width: 32
            sourceSize.height: 27
            source: "../../oem/icons/frost.png"
        }
    }

    Text {
        id: text_temperatur
        height: 40
        color: "#f4f5f7"
        text: Qw.temprature_unit_process(qbridge.ambient_temprature)
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 30
        font.family: idRoot.fontMedium
    }

    Text {
        id: text_temperatur_unit
        anchors.baseline: text_temperatur.baseline
        color: idRoot.fontUnitColor
        text: Qw.get_temprature_unit()
        font.pixelSize: 22
        font.family: idRoot.fontMedium
    }
}
