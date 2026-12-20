import QtQuick 2.0
import "../js/qwcommon.js" as Qw
import "../FirstTheme/MainWindows/"
import "../FirstTheme/MainWindows/BottomParts"
import "../FirstTheme/MainWindows/MidParts"

Item {
    id: idFirstMainItem
    width: 1920
    height: 720
    rotation: 0

    property bool  bg_flag: false


    Image {
        id: bg
        anchors.fill: parent
        source: "qrc:/Images/Theme3/bg.png"
//                Image {
//                    anchors.fill: parent
//                    source: "../Images/frame_red.png"
//                }
    }

    SpeedDial3{
        x: 94
        y: 58+3
        height: 625
        speed:qbridge.speed
        fuel_level:qbridge.fuel_level


//                NumberAnimation on fuel_level {
//                    from: 0
//                    to: 20
//                    duration: 8000
//                    loops: Animation.Infinite
//                }
//                 SequentialAnimation on speed {
//                     NumberAnimation  {
//                         from: 0
//                         to: 360
//                         duration: 22000
//                     }
//                     NumberAnimation {
//                         from: 360
//                         to: 0
//                         duration: 22000
//                     }
//                     loops: Animation.Infinite
//                 }
    }

    RpmDial3{
        x:1197
        y:53
        rpm:qbridge.rpm
        water_t:qbridge.engin_temprature
//        SequentialAnimation on rpm {
//            NumberAnimation  {
//                from: 0
//                to: 8000
//                duration: 10000
//                loops: Animation.Infinite
//            }
//        }

//        NumberAnimation  on water_t {
//            from: 50
//            to: 130
//            duration: 20000
//            loops: Animation.Infinite
//        }

    }

    HeadItems{
        x:600
        y: 35
    }

    BottomItems{
        y:635
        odo: idRoot.odoKm()
    }

    Image {
        id: image_indicate
        x: 35
        y: 317
        width: 39
        height: 39
        source: {
            switch(qbridge.main_indicate_ico)
            {
            case 0:
                return "";
            case 1:
                return "../../Images/FirstTheme/MainWindows/icon/ico_info_warning.png";

            case 2:
                return "../../Images/FirstTheme/MainWindows/icon/ico_red_warning.png";
            default:
                return "";
            }


        }

        fillMode: Image.PreserveAspectFit
    }



    Image {
        id: img_auto_off
        x: 35
        y: 375
        width: 35
        height: 45
        visible: idRoot.img_auto_visible
        source: qbridge.config_auto_start?"../../Images/FirstTheme/MainWindows/icon/ico_auto_off.png":"../../Images/FirstTheme/MainWindows/icon/ico_auto_on.png"
        fillMode: Image.PreserveAspectFit
    }


    Image {
        id: img_bat_fault
        x: 49
        y: 543
        width: 58
        height: 36
        source: "../../Images/FirstTheme/MainWindows/icon/ico_bat_fault.png"
        fillMode: Image.PreserveAspectFit
        visible: Qw.bat_fault_ico_visble()
    }



    Image {
        id: img_engine_fault
        x: 1767
        y: 563
        width: 62
        height: 38
        source: "../../Images/FirstTheme/MainWindows/icon/ico_engine_fault.png"
        fillMode: Image.PreserveAspectFit
        visible: Qw.engine_fault_ico_visble()
    }


    MidItems{
        x:726
        y:128
        info_panel_index: qbridge.info_panel_index
    }


    LimItem{
        x: 1142
        y: 128
    }

    CruiseItem{
        x: 640
        y: 133
    }

    Image {
        id: img_lamp_left
        x: 660
        y: 580
        width: 56
        height: 42
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_left.png"
        fillMode: Image.PreserveAspectFit
        visible: qbridge.light_left
    }

    Image {
        id: img_lamp_right
        x: 1199
        y: 578
        width: 56
        height: 42
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_right.png"
        fillMode: Image.PreserveAspectFit
        visible: qbridge.light_right
    }

    Image {
        id: img_air_bag
        x: 51
        y: 604
        width: 58
        height: 36
        visible: qbridge.air_bag_warning
        source: "../../Images/FirstTheme/MainWindows/icon/ico_airbag.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_eps
        x: 114
        y: 603
        width: 58
        height: 36
        visible: qbridge.eps_warning
        source: "../../Images/FirstTheme/MainWindows/icon/ico_dsc.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_abs
        x: 49
        y: 484
        width: 58
        height: 36
        visible: qbridge.abs_warning
        source: "../../Images/FirstTheme/MainWindows/icon/abs.png"
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_brake_fault_1
        x: 60
        y: 657
        width: 58
        height: 36
        visible: qbridge.brake_system_warning == 1 || qbridge.brake_system_warning == 3
        source: "../../Images/FirstTheme/MainWindows/icon/ico_brake_fault_red.png"
        fillMode: Image.PreserveAspectFit

        Image {
            id: img_brake_fault_2
            x: 65
            y: 0
            width: 58
            height: 36
            visible: qbridge.brake_system_warning == 2|| qbridge.brake_system_warning == 3
            source: "../../Images/FirstTheme/MainWindows/icon/ico_brake_fault_yello.png"
            fillMode: Image.PreserveAspectFit
        }
    }

    Image {
        id: img_engine_oil
        x: 1767
        y: 615
        width: 62
        height: 36
        source: Qw.oil_icos[qbridge.engine_oil_low]
        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: img_coolant_low
        x: 1697
        y: 615
        width: 62
        height: 38
        visible: qbridge.coolant_low_warning
        source: "qrc:/Images/FirstTheme/MainWindows/icon/coolant_low.png"
        fillMode: Image.PreserveAspectFit
    }

}







/*##^##
Designer {
    D{i:0;formeditorZoom:0.5}
}
##^##*/
