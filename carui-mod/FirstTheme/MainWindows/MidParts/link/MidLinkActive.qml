import QtQuick 2.0

// Porsche Link page, Wi-Fi mode: the phone's hotspot settings the unit joins.
Item {
    width: 460
    height: 344

    Text { y: 28; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: qsTr("Porsche Link")
           color: "#8b8e96"; font.pixelSize: 24; font.letterSpacing: 1.5; font.family: idRoot.fontMedium }
    Rectangle { x: (parent.width - width) / 2; y: 72; width: 120; height: 1; color: "#2b2d33" }

    Text {
        x: 30
        y: 98
        width: parent.width - 60
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: qsTr("Turn on your phone's hotspot with these settings:")
        color: "#f4f5f7"
        font.pixelSize: 24
        font.family: idRoot.fontRegular
    }

    Column {
        x: 40
        y: 190
        width: parent.width - 80
        spacing: 14
        Repeater {
            model: [[qsTr("Name"), qbridge.wifi_ap_name || "--"], [qsTr("Password"), "12345678"]]
            Item {
                width: parent.width
                height: 34
                Text { height: 34; verticalAlignment: Text.AlignVCenter; text: modelData[0]; color: "#8b8e96"; font.pixelSize: 22; font.family: idRoot.fontRegular }
                Text { anchors.right: parent.right; height: 34; verticalAlignment: Text.AlignVCenter; text: modelData[1]; color: "#f4f5f7"; font.pixelSize: 26; font.family: idRoot.fontMedium }
            }
        }
    }
}
