import QtQuick 2.0

Item {
    width: 1920
    height: 720

    Rectangle {
        id: rectangle
        color: "#000000"
        anchors.fill: parent
    }

    Text {
        id: text1
        x: 192
        y: 194
        width: 1436
        height: 298
        color: "#ff0000"
        text: qsTr("NOT ACTIVE")
        font.pixelSize: 180
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }


}

/*##^##
Designer {
    D{i:0;formeditorZoom:0.5}D{i:1}
}
##^##*/
