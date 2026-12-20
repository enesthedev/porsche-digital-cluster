import QtQuick 2.0

// Tiptronic selector (957-style): P R N D M in one line, the engaged position sits in a
// rounded gate window that slides between letters; the gear number follows after a divider
// (mirrors the "13 °C | 190203 km" block under the left dial). Unknown gear: no window, all grey.
Item {
    id: gearItem
    width: 290
    height: 46
    property color themeColor: (typeof idRoot !== "undefined" && idRoot.themeColor !== undefined) ? idRoot.themeColor : "#d81b8c"
    // qbridge.gear: 0 P, 1 R, 2 N, 3 D, 5 M
    readonly property var gates: [0, 1, 2, 3, 5]
    readonly property int idx: gates.indexOf(idRoot.v("gear"))      // v(): Test Mode / wtest.json can drive it
    readonly property int mg: (idx >= 3 && idRoot.v("manual_gear") > 0) ? idRoot.v("manual_gear") : 0
    readonly property int cell: 46

    Rectangle {     // gate window behind the engaged letter
        id: win
        visible: gearItem.idx >= 0
        x: Math.max(0, gearItem.idx) * gearItem.cell + 1
        y: 2
        width: gearItem.cell - 2
        height: 42
        radius: 8
        color: "#17181c"
        border.width: 2
        border.color: gearItem.themeColor
        Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    }

    Repeater {
        model: ["P", "R", "N", "D", "M"]
        Text {
            readonly property bool on: index === gearItem.idx
            x: index * gearItem.cell
            width: gearItem.cell
            height: gearItem.height
            text: modelData
            color: on ? "#ffffff" : "#5c5f67"
            font.pixelSize: on ? 30 : 26
            font.family: on ? idRoot.fontDial : idRoot.fontMedium
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    Rectangle {     // divider, same as the left footer's
        x: 5 * gearItem.cell + 12
        y: 12
        width: 2
        height: 20
        color: "#3a3d44"
        opacity: gearItem.mg > 0 ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }
    Text {          // engaged gear number (D with a known gear, or M)
        x: 5 * gearItem.cell + 24
        width: 30
        height: gearItem.height
        text: gearItem.mg > 0 ? gearItem.mg : ""
        color: "#ffffff"
        font.pixelSize: 34
        font.family: idRoot.fontDial
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        opacity: gearItem.mg > 0 ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }
}
