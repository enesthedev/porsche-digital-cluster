import QtQuick 2.0
import "../../js/qwcommon.js" as Qw

Item {
    id: item1
    width: 1920
    height: 157
    property int odo: 0;

    property bool show_belt: qbridge.belt_show
    property bool show_trip: qbridge.menu_main_index === 0
    property bool nview: qbridge.new_view


//    Image {
//        width: 1920
//        height: 157
//        source: "../../Images/FirstTheme/MainWindows/bottom/bg.png"
//    }

        BorderImage {
            id: img_cruise
            x: 1452
            y: 73
            width: 37
            height: 37
            visible: qbridge.config_cruise_status !== 1 &&qbridge.config_cruise_status !== 2&& qbridge.config_cruise_speed > 0
            source: "../../Images/FirstTheme/MainWindows/icon/cruise_white.png"
        }

        Text {
            id: text_lim
            x: 1420
            y: 74
            width: 69
            height: 34
            color: "#ffffff"
            text: "LIM"
            visible: qbridge.config_lim
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 30
            font.family: idRoot.fontMedium
            font.letterSpacing: 1.5
        }


        Text {
            id: text_speed_config
            x: 1505
            y: 76
            width: 75
            height: 34
            color: "#ffffff"
            text: {
                if(img_cruise.visible)
                    return Qw.limit_speed_value_process(qbridge.config_cruise_speed)+Qw.get_speed_unit()
                else
                    return Qw.limit_speed_value_process(qbridge.config_limit_speed)+Qw.get_speed_unit()

            }
            visible: img_cruise.visible + text_lim.visible
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 28
            font.family: idRoot.fontMedium
        }








    Image {
        id:img_line
        x:{
            if(nview)
                return show_trip?626-100:581-100
            else
                return show_trip?626:581

        }
        y:show_trip?5:53
        width: {
            if(nview)
                return show_trip?667+200:767+200
            else
                return show_trip?667:767
        }
        height: 4
        source: "../../Images/FirstTheme/MainWindows/bottom/bottom_line.png"

        Behavior on x {
            NumberAnimation {
                duration: 500
                easing.type: Easing.OutQuad // 缓动效果：开始快，结束慢
            }
       }

        Behavior on y {
            NumberAnimation {
                duration: 500
                easing.type: Easing.OutQuad
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: 500
                easing.type: Easing.OutQuad
            }
        }
    }


    Image {
        id: image_lamp_small
        x: 590
        y: 65
        width: 39
        height: 38
        visible: qbridge.light_small
        source: "../../Images/FirstTheme/MainWindows/icon/ico_lamp_small.png"
        fillMode: Image.PreserveAspectFit
        clip: true
    }

    Image {
        id: img_auto_off
        x: 636
        y: 65
        width: 35
        height: 45
        visible: idRoot.img_auto_visible
        source: qbridge.config_auto_start?"../../Images/FirstTheme/MainWindows/icon/ico_auto_off.png":"../../Images/FirstTheme/MainWindows/icon/ico_auto_on.png"
        fillMode: Image.PreserveAspectFit
    }


    Image {
        id: image_belt
        x: 685
        y: 57
        width: 39
        height: 52
        visible: qbridge.belt_warning
        source: "../../Images/FirstTheme/MainWindows/bottom/ico_belt_red.png"
        clip: true
        fillMode: Image.PreserveAspectFit
    }

    Text {
        id: text_odo
        x: 706
        y: 18
        width: 131
        height: 34
        color: "#ffffff"
        text:  Qw.lenth_unit_process(odo).toFixed(0)
        //text:"10000"
        font.pixelSize: 44
        font.family: idRoot.fontMedium
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        visible: show_trip
    }

    Text {
        id: text_odo_unit
        x: 843
        y: 27
        width: 69
        height: 24
        color: idRoot.fontUnitColor
        //text: "km"
        text: Qw.get_lenth_unit()
        horizontalAlignment: Text.AlignLeft
        font.pixelSize: 32
        font.family: idRoot.fontMedium
        font.letterSpacing: 0.5
        verticalAlignment: Text.AlignVCenter
        font.bold: false
        visible: show_trip
    }


    Text {
        id: text_trip
        x: 987
        y: 18
        width: 155
        height: 34
        color: "#ffffff"
        //text: "10000.5"
        text:  Qw.get_trip_a(odo)
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 44
        font.family: idRoot.fontMedium
        verticalAlignment: Text.AlignVCenter
        visible: show_trip
    }

    Text {
        id: text_trip_unit
        x: 1153
        y: 25
        width: 69
        height: 24
        color: idRoot.fontUnitColor
        text: Qw.get_lenth_unit()
        //text:"km"
        font.pixelSize: 32
        font.family: idRoot.fontMedium
        font.letterSpacing: 0.5
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        font.bold: false
        visible: show_trip
    }


    Text {
        id: text_time
        x: 730
        y: 65
        width: 111
        height: 34
        color: "#ffffff"
        text: "00:00"
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 44
        font.family: idRoot.fontMedium
        verticalAlignment: Text.AlignVCenter
    }


    TemperatureItem
    {
        x: 1062
        y: 61
        visible: !show_belt
        width: 130
        height: 50
    }


    Image {
        id: img_belt_1
        x: 1114
        y: 54
        width: 40
        height: 56
        visible: false   // 955: no rear belt sensors
        source: Qw.belt_ico[qbridge.belt_rl]
        fillMode: Image.PreserveAspectFit
        clip: true
    }

    Image {
        id: img_belt_2
        x: 1154
        y: 53
        width: 40
        height: 56
        fillMode: Image.PreserveAspectFit
        clip: true
        source: Qw.belt_ico[qbridge.belt_rm]
        visible: false   // 955: no rear belt sensors
    }

    Image {
        id: img_belt_3
        x: 1194
        y: 53
        width: 40
        height: 56
        fillMode: Image.PreserveAspectFit
        clip: true
        source: Qw.belt_ico[qbridge.belt_rr]
        visible: false   // 955: no rear belt sensors
    }


    Timer
    {
        running: true
        interval: 500
        repeat: true
        onTriggered:
        {
            var now = new Date()
            text_time.text = Qt.formatDateTime(now, "hh:mm")
        }
    }



}

/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:1.75}D{i:15;locked:true}D{i:16;locked:true}
D{i:17;locked:true}
}
##^##*/
