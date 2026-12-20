import QtQuick 2.0

Item {
    id: item1
    width: 490
    height: 490
    rotation: 0

    Rectangle{
        width: 400
        height: 100
        anchors.horizontalCenter: parent.horizontalCenter
        y:180
        color: "#000000"
        Text {
            anchors.fill: parent
            color: "#ff0000"
            text: qsTr("NOT ACTIVE")
            font.pixelSize: 60
            font.family: idRoot.fontMedium
            font.letterSpacing: 1.5
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

        }
    }

}

/*##^##
Designer {
    D{i:0;formeditorZoom:0.5}
}
##^##*/
