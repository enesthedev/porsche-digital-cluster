import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 491
    height: 490
    readonly property color accent: (typeof idRoot !== "undefined" && idRoot.themeColor) ? idRoot.themeColor : "#d81b8c"

    function wt2percent(input) {
            // 边界处理：小于60返回0，大于120返回100
            if (input <= 60) return 0;
            if (input >= 120) return 100;

            // 线性映射计算
            return (input - 60) * (100 / 60);
     }

    function et2percent(input) {
            // 边界处理
            if (input <= 60) return 0;
            if (input >= 150) return 100;

            // 线性映射计算
            // 公式：output = (input - 输入最小值) * (输出范围) / (输入范围)
            return (input - 60) * 100 / (150 - 60);
        }

    function bat2percent(input) {
            // 边界处理
            if (input <= 120) return 0;
            if (input >= 160) return 100;

            // 线性映射计算
            // 输入范围：160 - 120 = 40
            // 输出范围：100 - 0 = 100
            // 映射公式：(input - 120) * (100 / 40)
            return (input - 120) * 2.5;
        }

//    Image {
//        id: image_bg
//        x: 0
//        y: 0
//        width: 491
//        height: 490
//        source: "qrc:/FirstTheme/MainWindows/image/right_dail_bg.png"
//        fillMode: Image.PreserveAspectFit
//    }

        Image {
            id: image_date
            x: 84
            y: 113
            width: 56
            height: 56
            source: "../image/ico_date.png"
            sourceSize.width: 200
            fillMode: Image.PreserveAspectFit
        }

        Text {
            id: text_date
            x: 155
            y: 127
            width: 172
            height: 32
            color: "#f2f2f2"
            text: ""
            font.pixelSize: 32
            font.family: idRoot.fontRegular
        }

        Timer
        {
            running: true
            interval: 1000
            repeat: true
            onTriggered:
            {
                var now = new Date()
                text_date.text = Qt.formatDateTime(new Date(), Qw.get_date_format_str())
            }
        }


        Image {
            id: image_ico_wt
            x: 84
            y: 186
            width: 53
            height: 42
            fillMode: Image.PreserveAspectFit
            source: Qw.get_water_temperature_ico()

        }

        BorderImage {
            id: bimg_water
            x: 155
            y: 203
            width: 186
            height: 15
            source: "../image/bar_water_bg.png"
            Rectangle {
                width:  parent.width*wt2percent(idRoot.coolant)/100
                height: 15
                radius: 7
                color: accent
            }
        }

        Text {
            id: text_wt
            visible: false      // owner: no coolant / oil numbers
            x: 350
            y: 192
            width: 73
            height: 32
            color: "#f2f2f2"
            text: Qw.get_water_temperature_text()
            font.pixelSize: 32
            font.family: idRoot.fontRegular
        }

        Image {
            id: image_ico_et
            x: 84
            y: 248
            width: 53
            height: 42
            source: Qw.get_e_oil_temperature_ico()
            fillMode: Image.PreserveAspectFit
        }

        BorderImage {
            id: bimg_oil_temperature
            x: 155
            y: 265
            width: 186
            height: 15
            source: "../image/bar_water_bg.png"
            Rectangle {
                width: parent.width*et2percent(idRoot.oilTemp)/100
                height: 15
                radius: 7
                color: accent
            }
        }

        Text {
            id: text_et
            visible: false
            x: 353
            y: 257
            width: 73
            height: 32
            color: "#f2f2f2"
            text:  idRoot.oilTemp > 0 ? Qw.temprature_unit_process(idRoot.oilTemp) + Qw.get_temprature_unit() : "– –"
            font.pixelSize: 32
            font.family: idRoot.fontRegular
        }

        Image {
            id: image_ico2
            x: 85
            y: 312
            width: 53
            height: 42
            source: "../image/bat_white.png"
            fillMode: Image.PreserveAspectFit
        }

        BorderImage {
            id: bimg_bat
            x: 156
            y: 329
            width: 186
            height: 15
            source: "../image/bar_bat_bg.png"
            Rectangle {
                width: parent.width*bat2percent(qbridge.bat_vol)/100
                height: 15
                radius: 7
                color: accent
            }
        }

        Text {
            id: text_bat
            x: 349
            y: 318
            width: 73
            height: 32
            color: "#f2f2f2"
            text: (qbridge.bat_vol/10.0).toFixed(1)+"v"
            font.pixelSize: 32
            font.family: idRoot.fontRegular
        }



}



/*##^##
Designer {
    D{i:0;formeditorColor:"#000000";formeditorZoom:0.75}
}
##^##*/
