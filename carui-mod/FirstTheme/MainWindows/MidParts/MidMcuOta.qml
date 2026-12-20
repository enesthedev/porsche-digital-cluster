import QtQuick 2.0

Item {
    width: 490
    height: 490
    rotation: 0

    Text {
        id: text_head
        x: 169
        y: 49
        width: 420
        height: 36
        color: "#fcf8f8"
        text: "MCU OTA"
        font.pixelSize: 40
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        anchors.horizontalCenterOffset: 0
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Text {
        id: text_info
        x: 163
        y: 143
        width: 420
        height: 160
        color: "#fcf8f8"
        font.pixelSize: 30
        font.family: idRoot.fontRegular
        text: qbridge.mcu_ota
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: 0
    }
}

/*##^##
Designer {
    D{i:0;formeditorColor:"#808080";formeditorZoom:0.75}D{i:2}
}
##^##*/
