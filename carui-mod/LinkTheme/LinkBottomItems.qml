import QtQuick 2.0
import "../js/qwcommon.js" as Qw
import "../FirstTheme/MainWindows/BottomParts"

Item {
    width: 1920
    height: 140
    property int odo: 0;


    BottomSel{
        x:152
        y: 75
    }


    Text {
        id: text_speed
        x: 853
        y: 18
        width: 177
        height: 90
        color: "#f4eeee"
        text:  Qw.lenth_unit_process(qbridge.speed).toFixed(0)
        //text:  "128"
        font.pixelSize: 70
        font.family: idRoot.fontLight
        font.letterSpacing: -1
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_speed_unit
        x: 1026
        y: 37
        width: 57
        height: 30
        color: idRoot.fontUnitColor
        text: Qw.get_speed_unit()
        //text:"km/h"
        font.pixelSize: 24
        font.family: idRoot.fontMedium
        font.letterSpacing: 0.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_gear
        x: 1122
        y: 25
        z:2
        width: 79
        height: 73
        color: "#f5f3f3"
        text:Qw.gear_str[qbridge.gear]
        //text:"P"
        font.pixelSize: 65
        font.family: idRoot.fontLight
        font.letterSpacing: -1
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_odo
        x: 1327
        y: 95
        width: 124
        height: 34
        color: "#ffffff"
        text:  Qw.lenth_unit_process(odo).toFixed(0)
        //text:  "123"
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }


    Text {
        id: text_odo_unit
        x: 1459
        y: 95
        width: 81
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

    Image {
        id: image_tpms
        x: 1233
        y: 88
        width: 34
        height: 40
        visible: qbridge.tpms_warning
        source: "../../../Images/FirstTheme/MainWindows/icon/ico_tpms.png"
        fillMode: Image.PreserveAspectFit
        clip: true
    }



    Image {
        id: image_belt
        x: 1275
        y: 88
        width: 34
        height: 40
        visible: qbridge.belt_warning
        source: "../../../Images/FirstTheme/MainWindows/icon/ico_belt_red.png"
        clip: true
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: fuel_tank
        x: 631
        y: 96
        width: 46
        height: 35
        source:  qbridge.fuel_low_warning?"../Images/FirstTheme/MainWindows/fuel/fuel_tank_warning.png" : "../Images/FirstTheme/MainWindows/fuel/fuel_tank.png"
        //source:  "../Images/FirstTheme/MainWindows/fuel/fuel_tank_warning.png"

        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_fuel
        x: 705
        y: 94
        width: 200
        height: 69
        source: "qrc:/Images/SecondTheme/fuel/%1.png".arg(qbridge.fuel_level)
        //source: "qrc:/Images/SecondTheme/fuel/1.png"
        fillMode: Image.Stretch
    }

    Image {
        id: img_water_bg
        x: 971
        y: 99
        width: 200
        height: 35
        source: "qrc:/Images/SecondTheme/water_level_bg.png"
        clip: true
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_water_t
        x: 1176
        y: 93
        width: 47
        height: 36
        //source: "../Images/FirstTheme/MainWindows/water_temp.png"
        source: qbridge.engin_temprature<120? "../Images/FirstTheme/MainWindows/water_temp.png":"../Images/FirstTheme/MainWindows/water_temp_red.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_water_point
        x: 980+Qw.water_t_2_pos2(qbridge.engin_temprature)
        //x: 1148
        //x:  980
        y: 97
        width: 20
        height: 35
        source: "qrc:/Images/SecondTheme/water_level_point.png"
        fillMode: Image.PreserveAspectFit
    }


    //// 000b：正常     001b：越野    010b：进入    011b：锁定进入高度
    BorderImage {
        id: img_height
        x: 1545
        y: 90
        width: 65
        height: 40
        source: Qw.height_mode_icos[qbridge.config_height_mode]
        //source: "qrc:/Images/FirstTheme/MainWindows/icon/height_lock.png"
    }

    BorderImage {
        id: img_traction_mode
        x: 1615
        y: 90
        width: 43
        height: 40
        source: Qw.traction_mode_show_ico[qbridge.config_fraction_mode]
       //source: "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_4_yellow.png"
    }

    BorderImage {
        id: img_forword_warning
        x: 1615
        y: 55
        width: 35
        height: 35
        visible: qbridge.config_forword_warning
        source: "qrc:/Images/FirstTheme/MainWindows/icon/fordword_warning.png"
    }

    BorderImage {
        id: img_hdc
        x: 1677
        y: 90
        width: 45
        height: 40
        visible: qbridge.config_hdc
        source: "qrc:/Images/FirstTheme/MainWindows/icon/hdc.png"
    }

    BorderImage {
        id: img_zz_off
        x: 1740
        y: 77
        width: 35
        height: 56
        visible: qbridge.config_zz_off
        source: "qrc:/Images/FirstTheme/MainWindows/icon/ico_dsc_off.png"
    }

    Text {
        id: f
        x: 899
        y: 96
        width: 32
        height: 34
        color: "#ffffff"
        text: "F"
        font.pixelSize: 28
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

    Text {
        id: e
        x: 676
        y: 96
        width: 32
        height: 34
        color: "#ffffff"
        text: "E"
        font.pixelSize: 28
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

}

/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:1.1}
}
##^##*/
