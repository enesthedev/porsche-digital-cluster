import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 300
    height: 85

    Image {
         id: image
         x: 39
         y: 25
         width: 43
         height: 26
         source: "../../../Images/FirstTheme/MainWindows/icon/ico_range.png"
         fillMode: Image.PreserveAspectFit
   }

    Text {
        id: text_range
        x: 92
        y: 22
        width: 109
        height: 34
        color: "#ffffff"
        text: Qw.show_endurance_mileage()
        //text: "9999.0"
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

    Text {
        id: text_range_unit
        x: 216
        y: 22
        width: 84
        height: 34
        color: idRoot.fontUnitColor
        text: Qw.get_lenth_unit()
        // text: "miles"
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
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:1.75}
}
##^##*/
