import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

// Right dial, layout 0: clock (hero), date, instant consumption. Replaces the tyre-pressure page (no TPMS on this car).
Item {
    width: 491
    height: 490

    Text {
        id: text_time
        x: 95
        y: 138
        width: 300
        height: 104
        color: "#f4f5f7"
        font.pixelSize: 96
        font.family: idRoot.fontLight
        font.letterSpacing: -1
        fontSizeMode: Text.HorizontalFit
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_date
        x: 95
        y: 246
        width: 300
        height: 32
        color: "#8b8e96"
        font.pixelSize: 26
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle { x: 185; y: 300; width: 120; height: 1; color: "#2b2d33" }

    // instant consumption, centred. Battery voltage lives in the small left ring and range under the tach, so
    // neither is repeated here. idRoot.fuelInst: l/100 km from the shim's fuel counter (calibrate [fuel] scale
    // in PorscheUI.ini). Standing still (or no data) shows "– –".
    function consText() { return idRoot.fuelInstText }
    Row {
        y: 322
        height: 40
        spacing: 8
        anchors.horizontalCenter: parent.horizontalCenter
        Text {
            id: text_cons
            height: 40
            color: "#f4f5f7"
            text: consText()
            font.pixelSize: 30
            font.family: idRoot.fontRegular
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            anchors.baseline: text_cons.baseline
            color: idRoot.fontUnitColor
            text: idRoot.fuelInstUnit
            font.pixelSize: 22
            font.family: idRoot.fontMedium
        }
    }

    function tick() {
        var now = new Date()
        text_time.text = Qt.formatDateTime(now, qbridge.timeformat_24h ? "hh:mm" : "h:mm AP")
        text_date.text = Qt.formatDateTime(now, Qw.get_date_format_str())
    }
    Timer { running: true; interval: 1000; repeat: true; triggeredOnStart: true; onTriggered: tick() }
}
