import QtQuick 2.12
import QtQuick.Window 2.0
import "MidParts/link"
import "BottomParts"
import "RpmParts"
import "LeftDial"
import "RightDial"
import "../../js/qwcommon.js" as Qw

Item {
    id: idSecondMainItem
    width: 1920
    height: 720
    rotation: 0
    focus: true
    property bool show_dial: true

    Image {
        id: bg
        anchors.fill: parent
        source: "qrc:/Images/FirstTheme/MainWindows/bg.png"
    }

    TopIcoItems{
        x: 302
        y: 19
    }

    WarningIcoItems{
        x: 509
        y: 589
    }

    LeftDial{
        scale: 1.05
        x: 37
        y: 120
        visible: show_dial
        bg2:true
    }

    MidDial{
        id:idMidDial
        x: 634
        y: 5
        layer.enabled: true
        rpm:0
        speed:qbridge.speed
        Behavior on scale {
            NumberAnimation {
                duration: 500
                easing.type: Easing.OutQuad // 缓动效果：开始快，结束慢
            }
        }
        SequentialAnimation {
                    id: rotateSequence
                    running: true  // 启动时自动执行
                    loops: 1       // 只执行一次序列

                    PropertyAnimation {
                        target: idMidDial
                        property: "rpm"
                        from: 0
                        to: 8000
                        duration: 500
                    }

                    PropertyAnimation {
                        target: idMidDial
                        property: "rpm"
                        from: 8000
                        to: 0
                        duration: 1000
                        easing.type: Easing.InOutQuad  // 缓动效果
                    }

                    PropertyAnimation {
                        target: idMidDial
                        property: "rpm"
                        from: 0
                        to: qbridge.rpm
                        duration: 250
                        easing.type: Easing.InOutQuad  // 缓动效果
                    }

                    onFinished: {
                        idMidDial.rpm=Qt.binding(function() {
                            return qbridge.rpm;
                        });
                    }
                }

    }

    RightDial{
        scale: 1.05
        x: 1390
        y: 120
        visible: show_dial
        bg2:true
    }



    TemperatureItem{
        x: 142
        y: 556
        width: 130
        height: 50

    }

    GearItem{
        x:1690
        y:550

    }

    BeltItem
    {
        x: 495
        y: 468
        visible: false
    }


    Text {
        id: text_odo
        x: 79
        y: 600
        width: 275
        height: 34
        color: "#ffffff"
        text:  Qw.lenth_unit_process(idRoot.odoKm()).toFixed(0) + Qw.get_lenth_unit()
        //text:"10000"
        font.pixelSize: 37
        font.family: idRoot.fontMedium
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_time
        x: 276
        y: 561
        width: 112
        height: 34
        color: "#ffffff"
        text:"08:30"
        font.pixelSize: 28
        font.family: idRoot.fontMedium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }


    Timer
    {
        running: true
        interval: 500
        repeat: true
        onTriggered:
        {
            var now = new Date()
            if(qbridge.timeformat_24h)
                text_time.text = Qt.formatDateTime(now, "hh:mm")
            else
                text_time.text = Qt.formatDateTime(now, "hh:mm AP")
        }
    }

    ChassisItem{
        x: 1289
        y: 13
    }

    Text {
        id: text_mode
        x: 1553
        y: 557
        width: 178
        height: 52
        color: "#ffffff"
        text: qbridge.config_sport?"SPORT":"NORMAL"
        font.pixelSize: 37
        font.family: idRoot.fontMedium
        font.letterSpacing: 1.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }


    PropertyAnimation {
                id: fadeInAnimation
                target: idSecondMainItem
                property: "opacity"  // 要动画的属性
                from: 0              // 起始透明度
                to: 1                // 目标透明度
                duration: 3000       // 动画持续时间（毫秒）
                running: false       // 初始不运行，由按钮控制
                loops: 1             // 只执行一次
            }


    Keys.onUpPressed: {
        console.log("onUpPressed")
    }

    Keys.onDownPressed: {
        console.log("onDownPressed")
        if(qbridge.menu_level === 0)
        {
            qbridge.layout=2
        }
    }

    Keys.onEnterPressed: {
        if(qbridge.menu_level === 0)
        {
            qbridge.menu_level = 1
        }
        console.log("onEnterPressed main")
    }

    Keys.onPressed: {
        console.log("first key:"+event.key.toString(16))

    }

    Component.onCompleted: {
        fadeInAnimation.start()
    }

}







/*##^##
Designer {
    D{i:0;formeditorColor:"#000000";formeditorZoom:0.5}
}
##^##*/
