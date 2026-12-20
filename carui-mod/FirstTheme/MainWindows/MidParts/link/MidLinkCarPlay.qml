import QtQuick 2.0

// Porsche Link page, CarPlay mode: Bluetooth name to pair the iPhone with, then the session state in plain words
// (qbridge.ZlinkState, same order as Qw.zlink_state_names: 0 init, 1 authorise, 2 wait device, 3 starting,
// 4 started, 5 failed, 6 ended). While the session runs (4) MidLink hides this page and the video shows.
Item {
    width: 460
    height: 344

    readonly property var stateText: [qsTr("Preparing"), qsTr("Preparing"), qsTr("Waiting for iPhone"), qsTr("Connecting"),
                                      qsTr("Connected"), qsTr("Connection failed"), qsTr("Connection ended")]
    readonly property int st: qbridge.ZlinkState
    readonly property bool failed: !qbridge.wifi_state || st === 5

    Text { y: 28; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: qsTr("Porsche Link")
           color: "#8b8e96"; font.pixelSize: 24; font.letterSpacing: 1.5; font.family: idRoot.fontMedium }
    Rectangle { x: (parent.width - width) / 2; y: 72; width: 120; height: 1; color: "#2b2d33" }

    Text {
        x: 30
        y: 98
        width: parent.width - 60
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: qsTr("On your iPhone, connect to this Bluetooth device:")
        color: "#f4f5f7"
        font.pixelSize: 24
        font.family: idRoot.fontRegular
    }

    Item {
        x: 40
        y: 190
        width: parent.width - 80
        height: 34
        Text { height: 34; verticalAlignment: Text.AlignVCenter; text: qsTr("Bluetooth"); color: "#8b8e96"; font.pixelSize: 22; font.family: idRoot.fontRegular }
        Text { anchors.right: parent.right; height: 34; verticalAlignment: Text.AlignVCenter; text: qbridge.bt_name || "--"; color: "#f4f5f7"; font.pixelSize: 26; font.family: idRoot.fontMedium }
    }

    Row {       // status: small dot (accent, red on failure) + state
        x: (parent.width - width) / 2
        y: 266
        height: 34
        spacing: 12
        Rectangle { y: 12; width: 10; height: 10; radius: 5; color: failed ? idRoot.isoRed : (st === 6 ? "#8b8e96" : idRoot.themeColor) }
        Text {
            height: 34
            verticalAlignment: Text.AlignVCenter
            text: !qbridge.wifi_state ? qsTr("No network connection") : (stateText[st] || "")
            color: failed ? idRoot.isoRed : "#f4f5f7"
            font.pixelSize: 24
            font.family: idRoot.fontRegular
        }
    }
}
