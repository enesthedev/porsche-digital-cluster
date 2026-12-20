import QtQuick 2.0
import "MidParts/link"
import "BottomParts"
import "../../js/qwcommon.js" as Qw

Item {
    id: idFirstMainItem
    width: 1920
    height: 720
    rotation: 0

    Image {
        id: bg
        anchors.fill: parent
        source: "qrc:/Images/frame_red.png"

    }
    MidLink{
        x:500
        y:60
    }
}







/*##^##
Designer {
    D{i:0;formeditorZoom:0.5}
}
##^##*/
