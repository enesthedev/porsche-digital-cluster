import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

// Trip summary: title + four rows on one grid (icon | value right-aligned | unit on the same baseline).
Item {
    width: 490
    height: 490

    // Unknown values (no data from the bridge yet, NaN, or Qw's "---") show one dash style: "– –".
    readonly property string dash: "– –"
    function ok(x) { return typeof x === "number" && isFinite(x) }
    function or_dash(s) { return (s === undefined || s === "---" || s === "NaN") ? dash : s }
    // average speed as a whole number, like the speedo
    function avgSpeedText() {
        if (!ok(qbridge.trip_a) || !ok(qbridge.trip_speed_avg_a)) return dash
        var s = or_dash(Qw.show_avg_speed_a())
        return s === dash ? dash : "" + Math.round(parseFloat(s))
    }
    // driving time as h:mm, the way the OEM trip computer shows it
    function timeText() {
        var t = qbridge.trip_time_a
        if (!ok(t) || t < 0) return dash
        var m = Math.floor(t / 60)
        var mm = m % 60
        return Math.floor(m / 60) + ":" + (mm < 10 ? "0" : "") + mm
    }

    Text {
        id: text_head
        x: 95
        y: 92
        width: 300
        height: 34
        color: "#8b8e96"
        text: qsTr("行程信息")
        font.pixelSize: 24
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        fontSizeMode: Text.Fit
    }

    Rectangle { x: 185; y: 138; width: 120; height: 1; color: "#2b2d33" }

    Image {
        id: image1
        x: 112
        y: 164
        width: 46
        height: 32
        source: "../../../oem/icons/trip_clock.png"
        fillMode: Image.PreserveAspectFit
    }

    Text {
        id: text_time
        x: 170
        y: 160
        width: 110
        height: 40
        color: "#f4f5f7"
        text: timeText()
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_time_unit
        x: 292
        anchors.baseline: text_time.baseline
        color: idRoot.fontUnitColor
        text: "h"
        font.pixelSize: 22
        font.family: idRoot.fontMedium
    }

    Image {
        id: image2
        x: 112
        y: 218
        width: 46
        height: 32
        source: "../../../oem/icons/trip_road.png"
        fillMode: Image.PreserveAspectFit
    }

    Text {
        id: text_trip
        x: 170
        y: 214
        width: 110
        height: 40
        color: "#f4f5f7"
        text: ok(qbridge.trip_a) ? Qw.get_trip_a() : dash
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_trip_unit
        x: 292
        anchors.baseline: text_trip.baseline
        color: idRoot.fontUnitColor
        text: Qw.get_lenth_unit()
        font.pixelSize: 22
        font.family: idRoot.fontMedium
    }

    Image {
        id: image3
        x: 112
        y: 272
        width: 46
        height: 32
        source: "../../../oem/icons/fuel_white.png"
        fillMode: Image.PreserveAspectFit
    }

    Text {
        id: text_avg_fuel
        x: 170
        y: 268
        width: 110
        height: 40
        color: "#f4f5f7"
        text: idRoot.fuelAvgText
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_fuel_unit
        x: 292
        anchors.baseline: text_avg_fuel.baseline
        color: idRoot.fontUnitColor
        text: idRoot.fuelAvgUnit
        font.pixelSize: 22
        font.family: idRoot.fontMedium
    }

    Image {
        id: image4
        x: 112
        y: 326
        width: 46
        height: 32
        source: "../../../oem/icons/trip_speed.png"
        fillMode: Image.PreserveAspectFit
    }

    Text {
        id: text_speed_avg
        x: 170
        y: 322
        width: 110
        height: 40
        color: "#f4f5f7"
        text: avgSpeedText()
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_speed_unit
        x: 292
        anchors.baseline: text_speed_avg.baseline
        color: idRoot.fontUnitColor
        text: Qw.get_speed_unit()
        font.pixelSize: 22
        font.family: idRoot.fontMedium
    }
}
