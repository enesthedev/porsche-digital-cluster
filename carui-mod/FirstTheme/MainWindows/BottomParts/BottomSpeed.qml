import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 300
    height: 125

    Text {
        x: 23
        y: 24
        width: 37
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
         x: 70
         y: 21
         width: 50
         height: 38
         source: "qrc:/Images/FirstTheme/MainWindows/middle/trip/4.png"
         fillMode: Image.PreserveAspectFit
   }


    Text {
        x: 137
        y: 23
        width: 66
        height: 34
        color: "#ffffff"
        text: Qw.show_avg_speed()
        //text: "128"
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

    Text {
        id: text_unit
        x: 208
        y: 22
        width: 82
        height: 34
        color: idRoot.fontUnitColor
        text: Qw.get_speed_unit()
        //text: "km/h"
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
