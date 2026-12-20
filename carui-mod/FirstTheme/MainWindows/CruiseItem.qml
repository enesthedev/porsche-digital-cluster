import QtQuick 2.0
import QtQuick.Layouts 1.0
import "../../js/qwcommon.js" as Qw

Item {
    width: 110
    height: 80
    visible: qbridge.config_cruise_status !== 1 &&qbridge.config_cruise_status !== 2&& qbridge.config_cruise_speed > 0


    Image {
        x: 69
        y: 1
        width: 40
        height: 40
        visible: qbridge.config_cruise_status == 0 ||qbridge.config_cruise_status >=2

        source: {
            if(qbridge.config_cruise_status === 0)
                return "qrc:/Images/FirstTheme/MainWindows/icon/cruise_red.png"

            return "qrc:/Images/FirstTheme/MainWindows/icon/cruise_green.png"
        }

        fillMode: Image.PreserveAspectFit
    }



    Text {
        id: text_value
        x: 3
        y: 39
        width: 104
        height: 34
        color: "#FFFFFF"
        //text: qbridge.config_cruise_speed+"km/h"
        text:Qw.speed_value_process(qbridge.config_cruise_speed).toFixed(0)+Qw.get_speed_unit()
        font.pixelSize: 30
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.bold: false
        visible: qbridge.config_cruise_status !== 4
    }
}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:2}
}
##^##*/
