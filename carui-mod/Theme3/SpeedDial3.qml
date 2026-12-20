import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../js/qwcommon.js" as Qw

Item {
    width: 625
    height: 625
    property int speed: 0
    property int  fuel_level: 0


    function get_speed_angle()
    {
        if(qbridge.layout === Qw.Laytout.layout3_svr)
        {
            if(qbridge.unit_km)
                return 41.5+speed*0.875
            else
                return 41.5+speed*0.795
        }
        else
        {
            if(qbridge.unit_km)
                return 41.5+speed
            else
                return 41.5+speed*0.795
        }
    }

    function get_fuel_bg(level)
    {
        if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
            return "../Images/Theme3/fuel_black/%1.png".arg(level)
        }
        else
        {
            return "../Images/Theme3/fuel/%1.png".arg(level)
        }
    }

    function get_speed_bg()
    {
        if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
            if(Qw.is_sport_mode())
                return qbridge.unit_km?"../Images/Theme3/svw/dail_speed_bg_red.png":"../Images/Theme3/svw/dail_speed_mile_bg_red.png"
            else
                return qbridge.unit_km?"../Images/Theme3/svw/dail_speed_bg.png":"../Images/Theme3/svw/dail_speed_mile_bg.png"
        }
        else if(qbridge.layout === Qw.Laytout.layout5_svb)
        {
            if(Qw.is_sport_mode())
                return qbridge.unit_km?"../Images/Theme3/svb/dail_speed_bg_red.png":"../Images/Theme3/svb/dail_speed_mile_bg_red.png"
            else
                return qbridge.unit_km?"../Images/Theme3/svb/dail_speed_bg.png":"../Images/Theme3/svb/dail_speed_mile_bg.png"
        }
        else
        {
            if(Qw.is_sport_mode())
                return qbridge.unit_km?"../Images/Theme3/dail_speed_bg_red.png":"../Images/Theme3/dail_speed_mile_bg_red.png"
            else
                return qbridge.unit_km?"../Images/Theme3/dail_speed_bg.png":"../Images/Theme3/dail_speed_mile_bg.png"
        }
    }

    function get_logo()
    {
        if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
           return "../Images/Theme3/svw/logo_sv_white.png"
        }
        else if(qbridge.layout === Qw.Laytout.layout5_svb)
        {
           return "../Images/Theme3/svb/logo.png"
        }
        else
        {
            return "../Images/Theme3/logo_svr.png"
        }
    }

    function get_speed_text_color()
    {
        if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
           return "#000000"
        }
        else
        {
            return "#ffffff"
        }
    }


    function get_unit_text_color()
    {
        if(qbridge.layout === Qw.Laytout.layout4_svw)
        {
           return "#3b3b3b"
        }
        else
        {
            return "#f4eeee"
        }
    }

    function get_fuel_ico()
    {
        if(qbridge.fuel_low_warning)
        {
            return  "../Images/FirstTheme/MainWindows/fuel/fuel_tank_warning.png"
        }
        else
        {
            if(qbridge.layout === Qw.Laytout.layout4_svw)
            {
               return "../Images/FirstTheme/MainWindows/fuel/fuel_tank_blank.png"
            }
            else
            {
                return "../Images/FirstTheme/MainWindows/fuel/fuel_tank.png"
            }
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
        id: speed_bg
        x: 0
        y: 0
        width: 625
        height: 625
        //source: "qrc:/Images/Theme3/dail_speed_bg.png"
        source: get_speed_bg()
        fillMode: Image.PreserveAspectFit
        Image {
            id: speed_arrow
            x: 301
            y: 462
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
                    origin.x: 0
                    origin.y: -158
                    angle:get_speed_angle()
                }
            ]
        }

        Text {
            id: text_unit_2
            x: 277
            y: 349
            width: 57
            height: 25
            color: get_unit_text_color()
            text: Qw.get_speed_unit()
            font.pixelSize: 24
            font.family: idRoot.fontMedium
            font.letterSpacing: 0.5
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }


        Image {
            id: fuel_tank
            x: 289
            y: 490
            width: 51
            height: 39
            source: get_fuel_ico()
            fillMode: Image.PreserveAspectFit
        }



        BorderImage {
            id: bm_belt_r1
            x: 244
            y: 388
            width: 40
            height: 41
            source: Qw.belt_ico[qbridge.belt_rl]
            visible: false   // 955: no rear belt sensors
        }


        BorderImage {
            id: bm_belt_r2
            x: 286
            y: 388
            width: 40
            height: 41
            source: Qw.belt_ico[qbridge.belt_rm]
            visible: false   // 955: no rear belt sensors
        }

        BorderImage {
            id: bm_belt_r3
            x: 327
            y: 388
            width: 40
            height: 41
            source: Qw.belt_ico[qbridge.belt_rr]
            visible: false   // 955: no rear belt sensors
        }

        Text {
            id: text_unit_1
            x: 271
            y: 93
            width: 57
            height: 25
            color: get_unit_text_color()
            text: Qw.get_speed_unit()
            font.pixelSize: 24
            font.family: idRoot.fontMedium
            font.letterSpacing: 0.5
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }



        Image {
            id: fuel_level_bg
            x: 171
            y: 491
            width: 270
            height: 74
            source: get_fuel_bg(fuel_level)
            fillMode: Image.PreserveAspectCrop
        }



        Image {
            id: sv_logo
            x: 259
            y: 171
            width: 82
            height: 49
            source: get_logo()
            //source: "../Images/Theme3/svw/logo_sv_white.png"
            fillMode: Image.PreserveAspectFit
        }

        BorderImage {
            id: bm_belt_f2
            x: 315
            y: 220
            width: 40
            height: 41
            visible: qbridge.belt_show
            source: Qw.belt_ico[qbridge.belt_fr]
        }

        BorderImage {
            id: bm_belt_f1
            x: 252
            y: 220
            width: 40
            height: 41
            visible: qbridge.belt_show
            source: Qw.belt_ico[qbridge.belt_fl]
        }
    }



    Text {
        id: text_speed
        x: 201
        y: 261
        width: 201
        height: 83
        color: get_speed_text_color()
        text:  Qw.lenth_unit_process(speed).toFixed(0)
        font.pixelSize: 100
        font.family: idRoot.fontLight
        font.letterSpacing: -2
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

}

/*##^##
Designer {
    D{i:0;formeditorColor:"#808080";formeditorZoom:1.1}
}
##^##*/
