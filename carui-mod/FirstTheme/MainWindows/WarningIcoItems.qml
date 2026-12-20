import QtQuick 2.0
import QtQuick.Layouts 1.0
import "../../js/qwcommon.js" as Qw

Item {
    width: 190
    height: 110



    Image {
        id: img_coolant_low
        x: 119
        y: 16
        width: 50
        height: 38
        visible: qbridge.coolant_low_warning
        source: "qrc:/Images/FirstTheme/MainWindows/icon/coolant_low.png"
        fillMode: Image.PreserveAspectFit
    }


    Image {
        id: img_bat_fault
        x: 45
        y: 18
        width: 55
        height: 34
        source: "../../Images/FirstTheme/MainWindows/icon/ico_bat_fault.png"
        fillMode: Image.PreserveAspectFit
        visible: Qw.bat_fault_ico_visble()
    }

    Image {
        id: img_air_bag
        x: 127
        y: 67
        width: 51
        height: 36
        visible: qbridge.air_bag_warning
        source: "../../Images/FirstTheme/MainWindows/icon/ico_airbag.png"
        fillMode: Image.PreserveAspectFit
    }


    Image {
        id:img_zz_off
        x: 8
        y: 68
        width: 49
        height: 36
        visible:qbridge.config_zz_off
        source: "../../Images/FirstTheme/MainWindows/icon/ico_dsc_off.png"
        fillMode: Image.PreserveAspectFit
    }


    Image {
        id: img_engine_oil
        x: 59
        y: 70
        width: 62
        height: 36
        source: Qw.oil_icos[qbridge.engine_oil_low]
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_fuel_warning
        x: 3
        y: 17
        width: 40
        height: 36
        visible: qbridge.fuel_low_warning
        source: "qrc:/Images/FirstTheme/MainWindows/icon/fuel_warning.png"
        fillMode: Image.PreserveAspectFit
    }



}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50"}
}
##^##*/
