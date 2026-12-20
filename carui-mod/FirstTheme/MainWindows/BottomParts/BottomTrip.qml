import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 273
    height: 125
    Text {
        x: 16
        y: 22
        width: 31
        height: 30
        color: "#ffffff"
        text: Qw.get_trip_name()
        font.pixelSize: 28
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

    Image {
         id: image
         x: 53
         y: 19
         width: 50
         height: 38
         source: "qrc:/Images/FirstTheme/MainWindows/middle/trip/2.png"
         fillMode: Image.PreserveAspectFit
   }

    Text {
        id: text_trip
        x: 110
        y: 21
        width: 107
        height: 34
        color: "#ffffff"
        text: Qw.get_trip()
        //text: "123456"
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

    Text {
        id: text_range_unit
        x: 221
        y: 20
        width: 72
        height: 34
        color: idRoot.fontUnitColor
        text: Qw.get_lenth_unit()
        //text: "km"
        font.pixelSize: 32
        font.family: idRoot.fontMedium
        font.letterSpacing: 0.5
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

}

/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:2}
}
##^##*/
