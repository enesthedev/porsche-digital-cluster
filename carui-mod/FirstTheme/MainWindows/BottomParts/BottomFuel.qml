import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 300
    height: 125
    Text {
        x: 2
        y: 22
        width: 28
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
         x: 37
         y: 18
         width: 50
         height: 38
         source: "qrc:/Images/FirstTheme/MainWindows/middle/trip/1.png"
         fillMode: Image.PreserveAspectFit
   }

    Text {
        id: text_trip
        x: 97
        y: 20
        width: 77
        height: 34
        color: "#ffffff"
        text: idRoot.fuelAvgText
        //text: "99.9"
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

    Text {
        id: text_range_unit
        x: 182
        y: 20
        width: 117
        height: 34
        color: idRoot.fontUnitColor
        text: idRoot.fuelAvgUnit
        //text: "l/100km"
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
