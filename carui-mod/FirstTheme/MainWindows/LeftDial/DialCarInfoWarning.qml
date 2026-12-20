import QtQuick 2.0
import QtQuick.Controls 2.12

// Vehicle > Warnings: the vendor's active warning list, one per page. Row "Back" stays on top; Up / Down page through
// the warnings, OK leaves; the counter sits in the Back row's value column with the edit chevrons ("can page").
// TPMS (17) is skipped: this car has no sensors.
DialMenuList {
    id: page
    readonly property var list: (qbridge.warning_list || []).filter(function (w) { return w !== 17 })
    property int cur: 0
    onListChanged: cur = Math.max(0, Math.min(cur, list.length - 1))
    title: qsTr("Warnings")
    model: [qsTranslate("DialMainMenu", "Back")]
    values: [list.length > 1 ? (cur + 1) + " / " + list.length : ""]
    listHeight: rowHeight
    pageMode: true
    editing: list.length > 1            // Up / Down page through the list instead of moving the (single) row
    onAdjust: cur = Math.max(0, Math.min(list.length - 1, cur - dir))
    onEntered: id_sub.back()
    Component.onCompleted: forceActiveFocus()

    SwipeView {
        x: 65; y: 196
        width: 361; height: 226
        currentIndex: page.cur
        clip: true
        interactive: false
        orientation: Qt.Vertical
        Repeater {
            model: page.list.length
            WarningItem { warning_id: page.list[index] }
        }
    }

    Text {      // empty state
        visible: page.list.length === 0
        x: 95; y: 196; width: 300; height: 200     // centred in the free area under the Back row
        text: qsTr("No active warnings")
        color: "#8b8e96"
        font.family: idRoot.fontRegular
        font.pixelSize: 24
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
