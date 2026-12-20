import QtQuick 2.0
import QtQuick.Layouts 1.0
import "../../js/qwcommon.js" as Qw

Item {
    width: 420
    height: 70


    Image {
        id: image_lamp_small
        x: 9
        y: 15
        width: 39
        height: 38
        visible: qbridge.light_small
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_small.png"
        fillMode: Image.PreserveAspectFit
        clip: true
    }

    Image {
        id: img_lamp_high
        x: 55
        y: 15
        width: 56
        height: 42
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_high.png"
        fillMode: Image.PreserveAspectFit
        visible: qbridge.light_high
    }


    Image {
        id: img_lamp_rear_frog
        x: 181
        y: 14
        width: 58
        height: 42
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_rear_frog.png"
        fillMode: Image.PreserveAspectFit
        visible: qbridge.light_rear_frog
    }


    Image {
        id: img_lamp_front_frog
        x: 120
        y: 14
        width: 56
        height: 42
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_front_frog.png"
        fillMode: Image.PreserveAspectFit
        visible: qbridge.light_front_frog
    }

    Image {
        id: image_chass_level
        x: 312
        y: 14
        width: 100
        height: 50
        source: Qw.get_chassis_level_img()
        fillMode: Image.PreserveAspectFit
    }



}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50"}
}
##^##*/
