import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

// Vehicle > Differential Locks (also shown as a tip from LeftDial.qml: no id_sub there, so no Back row and no key
// focus, the wheel keys stay with the main screen). Caption under the image = qbridge.config_diff_lock state.
DialMenuList {
    id: page
    readonly property int lock: qbridge.config_diff_lock || 0
    title: qsTr("Differential Locks")
    model: typeof id_sub !== "undefined" ? [qsTranslate("DialMainMenu", "Back")] : []     // tip: no Back row
    listHeight: rowHeight
    pageMode: true
    onEntered: if (typeof id_sub !== "undefined") id_sub.back()
    Component.onCompleted: if (typeof id_sub !== "undefined") forceActiveFocus()

    Image {
        x: 145; y: 196
        width: 200; height: 200
        source: Qw.get_difflock_img()
        fillMode: Image.PreserveAspectFit
    }
    Text {
        x: 95; y: 400; width: 300; height: 30
        text: [qsTr("Open"), qsTr("Low range"), qsTr("Centre locked"), qsTr("Centre and rear locked")][page.lock] || qsTr("Open")   // as get_difflock_img
        color: "#8b8e96"
        font.family: idRoot.fontRegular
        font.pixelSize: 22
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
