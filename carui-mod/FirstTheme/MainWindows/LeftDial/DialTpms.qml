import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 490
    height: 490
    property var tire_warnin: [
        qsTr(""),
        qsTr("压力太高"),
        qsTr("压力较低"),
        qsTr("压力太低"),
        qsTr("传感器异常"),
    ]


    function get_press_unit() {
        switch(qbridge.press_unit)
        {
        case 0:
            return "psi";

        case 1:
            return "kPa";

        case 2:
            return "bar";

        default:
            return "bar";

        }
    }

    function press_unit_process(v) {
        switch(qbridge.press_unit)
        {
        case 0:
            return (v*14.503).toFixed(1);

        case 1:
            return (v*100).toFixed(0);

        case 2:
            return v.toFixed(1);

        default:
            return v.toFixed(2);

        }
    }


    // "---" until the sensors report (they only wake up above ~25 km/h)
    function press_text(v) {
        return v > 0 ? press_unit_process(v) : "---";
    }

    // Cayenne 955 top view, drawn 1:1 (oem/gen_cayenne955.py)
    Image {
        x: 82
        y: 52
        width: 327
        height: 327
        source: "../../../oem/cayenne955-top.png"
    }

    Text {
        id: text_lf
        x: 71
        y: 111
        width: 100
        height: 36
        color: "#f2f2f2"
        text: press_text(qbridge.tpms_fl)
        font.pixelSize: 30
        horizontalAlignment: Text.AlignRight
        font.family: idRoot.fontRegular
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_lr
        x: 71
        y: 279
        width: 100
        height: 36
        color: "#f2f2f2"
        text: press_text(qbridge.tpms_rl)
        font.pixelSize: 30
        horizontalAlignment: Text.AlignRight
        font.family: idRoot.fontRegular
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_rf
        x: 320
        y: 111
        width: 100
        height: 36
        color: "#f2f2f2"
        text: press_text(qbridge.tpms_fr)
        font.pixelSize: 30
        horizontalAlignment: Text.AlignLeft
        font.family: idRoot.fontRegular
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_rr
        x: 320
        y: 279
        width: 100
        height: 36
        color: "#f2f2f2"
        text: press_text(qbridge.tpms_rr)
        font.pixelSize: 30
        horizontalAlignment: Text.AlignLeft
        font.family: idRoot.fontRegular
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 95
        y: 390
        width: 300
        height: 30
        color: "#b8b8b8"
        text: qsTr("Measure > 25km/h")
        font.pixelSize: 22
        font.family: idRoot.fontMedium
        font.letterSpacing: 0.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        fontSizeMode: Text.Fit
    }

    Text {
        font.family: idRoot.fontMedium
        x: 195
        y: 420
        width: 100
        height: 24
        color: "#7a7a7a"
        text: get_press_unit()
        font.pixelSize: 18
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
