import QtQuick 2.0
import "./js/qwcommon.js" as Qw

Item {
    id: item1
    width: 1920
    height: 720

    Rectangle {
        id: rectangle
        color: "#000000"
        anchors.fill: parent
    }
    Image{
        y: 52
        width: 219
        height: 140
        source: "Images/bootlogo.png"
        anchors.horizontalCenterOffset: -66
        anchors.horizontalCenter: parent.horizontalCenter

    }
    Text {
        id: text_odo
        x: 393
        y: 250
        width: 1001
        height: 177
        color: "#d6e333"
        text: "reboot to upgrade ..."
        font.pixelSize: 64
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        layer.enabled: false
        layer.textureMirroring: ShaderEffectSource.MirrorVertically
    }


    Component.onCompleted: {
        text_date.text = Qt.formatDateTime(new Date(), Qw.get_date_format_str())
    }

}

/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:0.66}
}
##^##*/
