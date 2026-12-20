import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../js/qwcommon.js" as Qw

Item {
    width: 649
    height: 647
    property int rpm: 0
    property double rpm_value_arrow: rpm*280.1/8000+39.2
    //property double rpm_value_arrow:39.2
    //property double rpm_value_arrow:319.3
    property int water_t:0 //-60--195
    //property real  rpm_mask_end:0.875
    //property real  rpm_mask_start: rpm_mask_end-rpm*(282.0/360)/8000
    //property real  rpm_mask_end:0.78
     property real  rpm_mask_end:0.78*rpm/8000.0
    property real   rpm_mask_start: 0


    function get_kedu_text_color()
    {
        if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
           return "#111111"
        }
        else
        {
            return "#f5f3f3"
        }
    }

    function get_rpm_bg()
    {
        if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
            if(Qw.is_sport_mode())
                return "../Images/Theme3/svw/rpm_bg_red.png"
            else
                return "../Images/Theme3/svw/rpm_bg.png"
        }
        else if(qbridge.layout === Qw.Laytout.layout5_svb)
        {
            if(Qw.is_sport_mode())
                return "../Images/Theme3/svb/rpm_bg_red.png"
            else
                return "../Images/Theme3/svb/rpm_bg.png"
        }
        else
        {
            if(Qw.is_sport_mode())
                return "../Images/Theme3/rpm_bg_red.png"
            else
                return "../Images/Theme3/rpm_bg.png"

        }
    }

    function get_water_ico()
    {
        if(water_t>=120)
        {
            return "../Images/FirstTheme/MainWindows/water_temp_red.png"
        }
        else
        {
            if(qbridge.layout === Qw.Laytout.layout4_svw)
            {
                return "../Images/FirstTheme/MainWindows/water_temp_black.png"
            }
            else
            {
                return "../Images/FirstTheme/MainWindows/water_temp.png"
            }
        }
    }

    function get_water_bg()
    {
        if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
            return "../Images/Theme3/water_bg_black.png"
        }
        else
        {
            return "../Images/Theme3/water_bg.png"
        }
    }

    function get_arrow_png()
    {
        if(qbridge.layout === Qw.Laytout.layout5_svb)
        {
            return "../Images/Theme3/pointer3.png"
        }
        else  if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
            return "../Images/Theme3/pointer2.png"
        }
        else
        {
            return "../Images/Theme3/pointer.png"
        }
    }

    Image {
        id: image
        x: 0
        y: 0
        width: 649
        height: 647
        source:get_rpm_bg()
        //source: "../Images/Theme3/rpm_bg.png"
        fillMode: Image.PreserveAspectFit

        Rectangle {
            id: process
            x: 64
            y: 60
            width: 500
            height: 500
            radius: width/2
            color: "transparent"
            border.color:  Qw.is_sport_mode()?"#fd0000":"#4f4f4f"
            border.width: 80
            visible: false

        }

        Item {
            id: mask_item
            x: process.x
            y: process.y
            width: process.width
            height: process.height
            visible: false
            ConicalGradient {
                anchors.fill: parent
                //;angle: rpm_value_arrow-18
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#00000000" }
                    GradientStop { position: rpm_mask_start+0.000001; color: "#00000000" }

                    GradientStop { position: rpm_mask_start+0.000002; color: "#ffff0000" }
                    GradientStop { position: rpm_mask_end+0.000003; color: "#ffffffff" }

                    GradientStop { position: rpm_mask_end+0.000004; color: "#00000000" }
                    GradientStop { position: 1; color: "#00000000" }
                }
            }
        }


        OpacityMask {
            anchors.fill: process
            source: process
            maskSource: mask_item
            rotation: {
                //console.log("rpm:",rpm_mask_start,rpm_mask_end)
                return 219.3;
            }
        }



        Image {
            id: speed_arrow
            x: 305
            y: 469
            width: 12
            height: 122
            source: get_arrow_png()
            fillMode: Image.Stretch
            transform: [
                // 旋转
                // Rotation提供了坐标轴和原点属性
                // 坐标轴有axis.x, axis.y, axis.z分别表示x轴， y轴， z轴
                // origin.x和origin.y指定原点
                // angle属性可用指定顺时针旋转的度数
                Rotation {
                    origin.x: 10
                    origin.y: -158
                    angle:rpm_value_arrow
                }
            ]
        }

        Image {
            id: img_water_t
            x: 288
            y: 493
            width: 47
            height: 36
            source:get_water_ico()
            fillMode: Image.PreserveAspectFit
        }

        Image {
            id: img_water_level_bg
            x: 182
            y: 507
            width: 259
            height: 53
            source: get_water_bg()
            fillMode: Image.PreserveAspectFit
        }

        Image {
            id: img_water_level_arrow
            x: 181
            y: 501
            width: 21
            height: 25
            source: "../Images/Theme3/water_pointer.png"
            fillMode: Image.PreserveAspectFit
            transform: [
                // 旋转
                // Rotation提供了坐标轴和原点属性
                // 坐标轴有axis.x, axis.y, axis.z分别表示x轴， y轴， z轴
                // origin.x和origin.y指定原点
                // angle属性可用指定顺时针旋转的度数
                Rotation {
                    origin.x: 130
                    origin.y: -200
                    angle: Qw.water_t_2_angle_l3(water_t)
                }
            ]
        }


        //// 000b：正常     001b：越野    010b：进入    011b：锁定进入高度
        BorderImage {
            id: img_height
            x: 227
            y: 192
            width: 65
            height: 40
            source: Qw.height_mode_icos[qbridge.config_height_mode]
        }

        BorderImage {
            id: img_traction_mode
            x: 295
            y: 192
            width: 43
            height: 40
            source: Qw.traction_mode_show_ico[qbridge.config_fraction_mode]
        }

        BorderImage {
            id: img_hdc
            x: 359
            y: 207
            width: 45
            height: 40
            visible: qbridge.config_hdc
            source: "qrc:/Images/FirstTheme/MainWindows/icon/hdc.png"
        }

        BorderImage {
            id: img_zz_off
            x: 408
            y: 245
            width: 35
            height: 56
            visible: qbridge.config_zz_off
            source: "qrc:/Images/FirstTheme/MainWindows/icon/ico_dsc_off.png"
        }

        BorderImage {
            id: img_child_lock
            x: 390
            y: 376
            width: 43
            height: 40
            visible: qbridge.config_rear_child_lock
            source: "qrc:/Images/FirstTheme/MainWindows/icon/child_lock.png"
        }

        BorderImage {
            id: img_forword_warning
            x: 350
            y: 400
            width: 35
            height: 35
            visible: qbridge.config_forword_warning
            source: "qrc:/Images/FirstTheme/MainWindows/icon/fordword_warning.png"
        }

        Text {
            id: text1
            x: 45
            y: 80
            width: 85
            height: 36
            color: "#e52f2f"
            text: qbridge.config_fraction_mode+"-"+qbridge.fraction_gear
            font.pixelSize: 25
            font.family: idRoot.fontRegular
            visible: false
        }

        Text {
            id: rt0
            x: 148
            y: 436
            z:2
            width: 51
            height: 70
            color: get_kedu_text_color()
            text:"0"
            font.pixelSize: 75
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            id: rt1
            x: 71
            y: 330
            width: 51
            height: 70
            color: get_kedu_text_color()
            text: "1"
            font.pixelSize: 65
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            z: 2
        }

        Text {
            id: rt2
            x: 76
            y: 192
            width: 51
            height: 70
            color: get_kedu_text_color()
            text: "2"
            font.pixelSize: 65
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            z: 2
        }

        Text {
            id: rt3
            x: 164
            y: 96
            width: 51
            height: 70
            color: get_kedu_text_color()
            text: "3"
            font.pixelSize: 65
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            z: 2
        }

        Text {
            id: rt4
            x: 293
            y: 46
            width: 51
            height: 70
            color: get_kedu_text_color()
            text: "4"
            font.pixelSize: 65
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            z: 2
        }

        Text {
            id: rt5
            x: 414
            y: 86
            width: 51
            height: 70
            color: get_kedu_text_color()
            text: "5"
            font.pixelSize: 65
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            z: 2
        }

        Text {
            id: rt6
            x: 498
            y: 192
            width: 51
            height: 70
            color: get_kedu_text_color()
            text: "6"
            font.pixelSize: 65
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            z: 2
        }

        Text {
            id: rt8
            x: 430
            y: 443
            width: 51
            height: 70
            color: get_kedu_text_color()
            text: "8"
            font.pixelSize: 65
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            z: 2
        }

        Text {
            id: rt7
            x: 504
            y: 330
            width: 51
            height: 70
            color: get_kedu_text_color()
            text: "7"
            font.pixelSize: 65
            font.family: idRoot.fontRegular
            font.letterSpacing: -1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            z: 2
        }

    }



    Text {
        id: text_gear
        x: 275
        y: 242
        z:2
        width: 87
        height: 134
        color: get_kedu_text_color()
        text:Qw.get_gear_str()
        font.pixelSize: 100
        font.family: idRoot.fontLight
        font.letterSpacing: -2
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

}





/*##^##
Designer {
    D{i:0;formeditorZoom:1.1}D{i:2;locked:true}D{i:3;locked:true}D{i:12;locked:true}
}
##^##*/
