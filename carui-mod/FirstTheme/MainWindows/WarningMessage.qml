import QtQuick 2.0
import "../../js/qwcommon.js" as Qw

// Warning card in the centre of the tachometer (takes the place of the big speed read-out while a warning is up;
// MidDial keeps the speed as a compact line under it). E3 style: a large free-standing ISO icon in the severity
// colour (the same glyph as its footer telltale), the message, then the action to take. No ring or side arcs. main.qml decides which warning is shown
// (idRoot.warnCard: queue + priority, red first; OK dismisses it). Messages reuse the vendor's translated tip strings (Qw.tips_text).
Item {
    id: msg
    width: 380
    height: 176

    readonly property string wid: idRoot.warnCard
    readonly property string cls: wid.charAt(0)
    readonly property bool red: cls === "r" || cls === "n"
    // ISO colour of the message; the action line uses it on the dark face, and falls back to the text colour
    // over a light or red/amber-like fill (where the icon gets a dark plate instead)
    readonly property color iso: red ? idRoot.isoRed : (cls === "a" ? idRoot.isoAmber : idRoot.isoWhite)
    readonly property color tone: idRoot.centerNeedsPlate ? idRoot.centerText : (cls === "i" ? idRoot.centerMuted : iso)
    readonly property string stop: qsTr("Stop the vehicle safely")
    readonly property string workshop: qsTr("Visit a workshop")
    // which opening the door message names: bonnet, tailgate, else a door
    readonly property string doorIcon: idRoot.v("door_hood") ? "hood" : (idRoot.v("rear_tail_box") ? "tailgate" : "door")
    readonly property string doorText: idRoot.v("door_hood") ? qsTr("Bonnet open") : (idRoot.v("rear_tail_box") ? qsTr("Tailgate open") : qsTr("Door open"))
    readonly property var defs: ({
        "r_brake":   { i: "brake",     t: Qw.tips_text[29], s: stop },
        "r_oil":     { i: "oil",       t: Qw.tips_text[33], s: stop },
        "r_coolant": { i: "coolant",   t: Qw.tips_text[28], s: stop },
        "r_bat":     { i: "battery",   t: Qw.tips_text[31], s: stop },
        "r_airbag":  { i: "airbag",    t: Qw.tips_text[26], s: stop },
        "n_hb":      { i: "handbrake", t: qsTr("Parking brake applied"), s: qsTr("Release the parking brake") },
        "n_door":    { i: doorIcon,    t: doorText, s: stop },
        "n_belt":    { i: "belt",      t: qsTr("Fasten seat belt"), s: "" },
        "a_engine":  { i: "engine",    t: Qw.tips_text[25], s: workshop },
        "a_abs":     { i: "abs",       t: Qw.tips_text[30], s: workshop },
        "a_eps":     { i: "steering",  t: Qw.tips_text[27], s: workshop },
        "a_oil":     { i: "oil",       t: Qw.tips_text[idRoot.v("engine_oil_low") === 3 ? 34 : 32], s: qsTr("Check at next stop") },
        "a_fuel":    { i: "fuel",      t: Qw.tips_text[19], s: "" },
        "a_service": { i: "service",   t: Qw.tips_text[35], s: workshop },
        "i_door":    { i: doorIcon,    t: doorText, s: "" }
    })
    readonly property var def: defs[wid] || { i: "", t: "", s: "" }
    visible: wid !== ""
    onWidChanged: if (wid !== "") reveal.restart()

    Item {
        id: body
        width: msg.width
        height: msg.height

        Icon {      // sits 14 px above the text block, so it rises when a message wraps to two lines
            id: icon
            x: (msg.width - width) / 2
            // tight PNG (height = ink): 60 high with a 100 px width cap
            loadHeight: 88              // decode at the full card size, so aspect doesn't depend on height
            height: Math.min(60, Math.round(100 / aspect))
            width: Math.round(height * aspect)
            y: texts.y - 14 - height
            name: msg.def.i
            color: (msg.cls === "i" || idRoot.centerNeedsPlate) ? idRoot.centerText : msg.iso
        }

        Column {    // message + action, bottom-anchored above the hairline; each wraps to at most two lines
            id: texts
            x: 20
            width: msg.width - 40
            y: 148 - height
            spacing: 10
            Text {
                width: parent.width
                color: idRoot.centerText
                text: msg.def.t
                font.pixelSize: 30
                font.family: idRoot.fontMedium
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                lineHeight: 0.95
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                visible: text !== ""
                width: parent.width
                color: msg.tone
                text: msg.def.s
                font.pixelSize: 22
                font.family: idRoot.fontMedium
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
        }

        Rectangle {     // hairline between the message and the speed line
            x: (msg.width - width) / 2
            y: 166
            width: 120
            height: 1
            color: "#2b2d33"
        }
    }

    ParallelAnimation {     // a message arrives: short rise + fade
        id: reveal
        NumberAnimation { target: body; property: "opacity"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
        NumberAnimation { target: body; property: "y"; from: 8; to: 0; duration: 320; easing.type: Easing.OutCubic }
    }
}
