import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

// Right dial, telemetry page. AFR/lambda are not on the MCU feed (no OBD on the Linux side), so the hero is the
// charging system: battery voltage on an 11-15 V bar (engine off ~12.4 V rested, engine on 13.5-14.6 V charging).
// Below: instant consumption, oil, outside, range, average speed, rpm, all from qbridge via idRoot.v() (test overrides).
Item {
    id: tele
    width: 491
    height: 490

    // tuning knobs
    property real barMin: 11
    property real barMax: 15
    property real lowV: 12.0        // below: weak battery (engine off) / not charging
    property real chgLo: 13.4       // charging window
    property real chgHi: 14.8

    property real volt: idRoot.v("bat_vol") / 10.0
    property bool live: volt > 0
    property bool running: idRoot.v("rpm") > 400
    property bool warn: live && (volt < lowV || (running && (volt < chgLo || volt > chgHi)))
    property color valueColor: warn ? "#f2b824" : "#f4f5f7"
    function status() {
        if (!live) return ""
        if (running) return (volt < chgLo || volt > chgHi) ? qsTr("Charging fault") : qsTr("Charging")
        return volt < lowV ? qsTr("Battery low") : qsTr("Engine off")
    }

    Text {
        y: 84
        width: parent.width
        color: "#8b8e96"
        text: qsTr("Battery") + "  V"
        font.pixelSize: 24
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
    }

    Text {
        y: 108
        width: parent.width
        height: 96
        color: tele.valueColor
        text: tele.live ? tele.volt.toFixed(1) : "– –"
        font.pixelSize: 88
        font.family: idRoot.fontLight
        font.letterSpacing: -1
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // 11 <-> 15 V bar, charging window marked
    Item {
        id: bar
        x: 120
        y: 214
        width: 250
        height: 40
        function pos(v) { return (Math.max(tele.barMin, Math.min(tele.barMax, v)) - tele.barMin) / (tele.barMax - tele.barMin) * width }

        Rectangle { y: 9; width: parent.width; height: 2; color: "#2b2d33" }
        Rectangle { x: bar.pos(tele.chgLo); y: 8; width: bar.pos(tele.chgHi) - bar.pos(tele.chgLo); height: 4; color: idRoot.themeColor2; opacity: 0.6 }
        Rectangle {     // marker
            visible: tele.live
            x: bar.pos(tele.volt) - 3
            y: 3
            width: 6
            height: 14
            radius: 2
            color: tele.warn ? "#f2b824" : idRoot.themeColor
            Behavior on x { NumberAnimation { duration: 180 } }
        }
        Text { y: 22; color: "#8b8e96"; text: tele.barMin; font.pixelSize: 16; font.family: idRoot.fontMedium }
        Text { y: 22; x: bar.pos(14) - width / 2; color: "#8b8e96"; text: "14"; font.pixelSize: 16; font.family: idRoot.fontMedium }
        Text { y: 22; anchors.right: parent.right; color: "#8b8e96"; text: tele.barMax; font.pixelSize: 16; font.family: idRoot.fontMedium }
        Text {
            y: -24
            width: parent.width
            color: tele.warn ? "#f2b824" : "#6b6e76"
            text: tele.status()
            font.pixelSize: 16
            font.family: idRoot.fontMedium
            font.letterSpacing: 1
            horizontalAlignment: Text.AlignHCenter
        }
    }

    Rectangle { x: 185; y: 266; width: 120; height: 1; color: "#2b2d33" }

    // secondary read-outs from the MCU feed: label left, value right, two columns.
    // A raw 0 means "not delivered" for these (oil/coolant at exactly 0 degrees is the accepted blind spot).
    function temp(t) { return t === 0 ? "– –" : "" + Qw.temprature_unit_process(t) }
    function cons() { return idRoot.fuelInstText }   // l/100 km moving, l/h at idle
    function range() { var r = Qw.show_endurance_mileage(); return (r === "---" || r === "0") ? "– –" : r }
    Repeater {
        model: [
            { l: qsTr("Consumption"), v: tele.cons(), u: idRoot.fuelInstUnit.replace("km", "") },
            { l: qsTr("Outside"), v: "" + Qw.temprature_unit_process(qbridge.ambient_temprature), u: Qw.get_temprature_unit() },
            { l: qsTr("Range"),   v: tele.range(), u: Qw.get_lenth_unit() },
            { l: qsTr("Avg speed"), v: qbridge.trip_speed_avg_auto > 0 ? "" + Math.round(qbridge.trip_speed_avg_auto) : "– –", u: qbridge.unit_km ? "km/h" : "mph" },
            { l: qsTr("Engine"),  v: tele.running ? "" + Math.round(idRoot.v("rpm")) : "– –", u: "rpm" }
        ]
        Item {
            x: index % 2 ? 253 : 73
            y: 280 + Math.floor(index / 2) * 38
            width: 165
            height: 34
            Text {
                anchors.baseline: val.baseline
                color: "#8b8e96"
                text: modelData.l
                font.pixelSize: 18
                font.family: idRoot.fontMedium
            }
            Text {
                id: val
                anchors.right: unit.left
                anchors.rightMargin: 4
                height: parent.height
                color: "#f4f5f7"
                text: modelData.v
                font.pixelSize: 26
                font.family: idRoot.fontRegular
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                id: unit
                anchors.right: parent.right
                anchors.baseline: val.baseline
                width: 40
                color: idRoot.fontUnitColor
                text: modelData.u
                font.pixelSize: 16
                font.family: idRoot.fontMedium
            }
        }
    }
}
