import QtQuick 2.0
import "../js/qwcommon.js" as Qw
import "../FirstTheme/MainWindows/"
import "../FirstTheme/MainWindows/MidParts"

Item {
    width: 1920
    height: 720
    rotation: 0

    property bool  bg_flag: false

    Image {
        id: bg
        anchors.fill: parent
        source: "qrc:/Images/LinkTheme/bg.png"
//        Image {
//            anchors.fill: parent
//            source: "../Images/frame_red.png"
//        }
    }


    BorderImage {
        id: bm_belt_f1
        x: 488
        y: 84
        width: 40
        height: 41
        visible: qbridge.belt_show
        source: Qw.belt_ico[qbridge.belt_fl]
    }

    BorderImage {
        id: bm_belt_f2
        x: 534
        y: 84
        width: 40
        height: 41
        visible: qbridge.belt_show
        source: Qw.belt_ico[qbridge.belt_fr]
    }

    BorderImage {
        id: bm_belt_r1
        x: 1328
        y: 85
        width: 40
        height: 41
        source: Qw.belt_ico[qbridge.belt_rl]
        visible: false   // 955: no rear belt sensors
    }

    BorderImage {
        id: bm_belt_r2
        x: 1370
        y: 85
        width: 40
        height: 41
        source: Qw.belt_ico[qbridge.belt_rm]
        visible: false   // 955: no rear belt sensors
    }

    BorderImage {
        id: bm_belt_r3
        x: 1412
        y: 85
        width: 40
        height: 41
        source: Qw.belt_ico[qbridge.belt_rr]
        visible: false   // 955: no rear belt sensors
    }


    Image {
        id: img_auto_off
        x: 33
        y: 375
        width: 35
        height: 45
        visible: idRoot.img_auto_visible
        source: qbridge.config_auto_start?"../../Images/FirstTheme/MainWindows/icon/ico_auto_off.png":"../../Images/FirstTheme/MainWindows/icon/ico_auto_on.png"
        fillMode: Image.PreserveAspectFit
    }


    Image {
        id: img_bat_fault
        x: 35
        y: 517
        width: 58
        height: 36
        source: "../../Images/FirstTheme/MainWindows/icon/ico_bat_fault.png"
        fillMode: Image.PreserveAspectFit
        visible: Qw.bat_fault_ico_visble()
    }

    Image {
        id: img_engine_fault
        x: 1803
        y: 601
        width: 62
        height: 38
        source: "../../Images/FirstTheme/MainWindows/icon/ico_engine_fault.png"
        fillMode: Image.PreserveAspectFit
        visible: Qw.engine_fault_ico_visble()
    }

    Image {
        id: img_engine_oil
        x: 1803
        y: 650
        width: 62
        height: 36
        source: Qw.oil_icos[qbridge.engine_oil_low]
        fillMode: Image.PreserveAspectFit
    }


    HeadItems{
        x:600
        y: 35
    }



    MidItems{
        x:72
        y:163
        info_panel_index: qbridge.info_panel_left_index
    }


    MidLink{
        x:710
        y:128
        width: 510
        height: 384
    }

    Rectangle{
        x: 542
        y: 129
        width: 835
        height: 470
        visible: false

    }

    MidItems{
        x:1384
        y:128
        info_panel_index: qbridge.info_panel_right_index
        is_interactive:false
    }

    LimItem{
        x: 1406
        y: 120
    }

    CruiseItem{
        x: 1293
        y: 144
    }

    LinkBottomItems{
        y:570
        odo: idRoot.odoKm()
    }


    Image {
        id: img_lamp_left
        x: 660
        y: 609
        width: 56
        height: 42
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_left.png"
        fillMode: Image.PreserveAspectFit
        visible: qbridge.light_left
    }

    Image {
        id: img_lamp_right
        x: 1207
        y: 605
        width: 56
        height: 42
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_right.png"
        fillMode: Image.PreserveAspectFit
        visible: qbridge.light_right
    }

    Image {
        id: img_air_bag
        x: 51
        y: 622
        width: 58
        height: 36
        visible: qbridge.air_bag_warning
        source: "../../Images/FirstTheme/MainWindows/icon/ico_airbag.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_eps
        x: 115
        y: 624
        width: 58
        height: 36
        visible: qbridge.eps_warning
        source: "../../Images/FirstTheme/MainWindows/icon/ico_dsc.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_abs
        x: 35
        y: 473
        width: 58
        height: 36
        visible: qbridge.abs_warning
        source: "../../Images/FirstTheme/MainWindows/icon/abs.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_brake_fault_1
        x: 51
        y: 664
        width: 58
        height: 36
        visible: qbridge.brake_system_warning == 1|| qbridge.brake_system_warning == 3
        source: "../../Images/FirstTheme/MainWindows/icon/ico_brake_fault_red.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_brake_fault_2
        x: 115
        y: 664
        width: 58
        height: 36
        visible: qbridge.brake_system_warning == 2|| qbridge.brake_system_warning == 3
        source: "../../Images/FirstTheme/MainWindows/icon/ico_brake_fault_yello.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_coolant_low
        x: 1729
        y: 650
        width: 62
        height: 38
        visible: qbridge.coolant_low_warning
        source: "qrc:/Images/FirstTheme/MainWindows/icon/coolant_low.png"
        fillMode: Image.PreserveAspectFit
    }

    Text {
        id: text_link
        x: 162
        y: 133
        width: 282
        height: 46
        color: "#f8ebeb"
        text: qbridge.key_link_mode?qsTr("长按OK操作菜单"):qsTr("长按OK控制投屏")
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignHCenter
    }


}





/*##^##
Designer {
    D{i:0;formeditorColor:"#c0c0c0";formeditorZoom:0.66}D{i:1;locked:true}
}
##^##*/
