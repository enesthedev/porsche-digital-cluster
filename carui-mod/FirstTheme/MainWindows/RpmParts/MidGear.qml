import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 337
    height: 299
    rotation: 0

    Text {
        id: text_gear
        x: 114
        y: 62
        z:2
        width: 106
        height: 109
        color: "#f5f3f3"
        text:Qw.get_gear_str()
        //text:"P"
        font.pixelSize: 140
        font.family: idRoot.fontLight
        font.letterSpacing: -3
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }




    Text {
        id: text_mode
        x: 8
        y: 177
        width: 321
        height: 57
        color: Qw.get_mode_color(qbridge.driver_mode)
        text: Qw.get_mode_text(qbridge.driver_mode)
        //text:"XXXX"
        font.pixelSize: 40
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        z: 2
    }



}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:1.66}
}
##^##*/
