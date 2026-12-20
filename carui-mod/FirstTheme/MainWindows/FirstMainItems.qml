import QtQuick 2.12
import QtQuick.Window 2.0
import "MidParts"
import "BottomParts"
import "RpmParts"
import "LeftDial"
import "RightDial"
import "../../js/qwcommon.js" as Qw

Item {
    id: idFirstMainItem
    width: 1920
    height: 720
    rotation: 0
    focus: true

    Rectangle { anchors.fill: parent; color: "#000000" }
    Image {
        id: bg
        anchors.fill: parent
        visible: false
        source: "qrc:/Images/FirstTheme/MainWindows/bg.png"
        //        Image {
        //            anchors.fill: parent
        //            source: "../../Images/frame_red.png"
        //            visible: true

        //        }
    }

    OilTemperatureDial{
        x: 11+7
        y: 144
    }

    LeftDial{
        id: idLeftDial
        x: 221
        y: 86
    }

    MidDial{
        id:idMidDial
        x: 634
        y: 5
        z:2
        layer.enabled: true
        rpm: idRoot.v("rpm")    // the start-up sweep is WelcomeSequence (idRoot.needleSweep)
        speed: idRoot.v("speed")
        Behavior on scale {
            NumberAnimation {
                duration: 500
                easing.type: Easing.OutQuad // 缓动效果：开始快，结束慢
            }
        }

    }
    RightDial{
        id: idRightDial
        x: 1232
        y: 86
        z: 1    // above the water gauge, below the tachometer
    }

    WaterTemperatureDial{
        x: 1530
        y: 141
    }

    // ---- footer: one baseline row (y 594..634), each block centred under its dial ----
    // warning telltales: second footer row, powertrain under the left dial, brakes / restraints under the right
    WarningTelltales{   // sizes by role (Telltale)
        x: 0
        y: 650
    }

    // OEM E3: PARK in the gap at the tachometer's lower right, past the fuel bar's "1" (placed by its centre)
    Telltale { x: 1280 - width / 2; y: 585 - height / 2; height: 38; role: "critical"; icon: "handbrake"; color: idRoot.isoRed; active: !!idRoot.v("hand_brake") }

    SeatBelts {         // per-seat belt figures at telltale size, OEM E3 style in the gap left of the tachometer's foot
        x: 624
        y: 544
        z: 3
    }

    TemperatureItem{
        id: item_temp
        y: 594
        height: 40
        anchors.right: odo_sep.left
        anchors.rightMargin: 22
    }

    Rectangle { id: odo_sep; x: 411; y: 603; width: 1; height: 22; color: "#3a3c42" }

    Row {               // odo + outside temperature sit a little left of the dial centre to clear the belt figures
        x: 434
        y: 594
        height: 40
        spacing: 6
        Text {
            id: text_odo
            height: 40
            color: "#f4f5f7"
            text:  Qw.lenth_unit_process(idRoot.odoKm()).toFixed(0)
            font.pixelSize: 30
            font.family: idRoot.fontMedium
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            anchors.baseline: text_odo.baseline
            color: idRoot.fontUnitColor
            text: Qw.get_lenth_unit()
            font.pixelSize: 22
            font.family: idRoot.fontMedium
        }
    }

    GearItem{       // centred under the right dial (this car has no drive-mode switch, so no mode text)
        x: 1477 - 5 * 46 / 2   // the five letters centred under the right dial; the gear number hangs to the right
        y: 580
    }

    LightTelltales { }  // screen coordinates: a row in the top band, left of the left turn arrow

    // header right: ride height over the right dial (no chassis-mode text: this car has no selectable damper mode)

    Image {
        x: 1477 - width / 2
        y: 52 - height / 2
        width: 82
        height: 37
        visible: qbridge.config_chassis_level >= 0 && qbridge.config_chassis_level <= 4
        source: visible ? Qw.get_chassis_level_img() : ""
        fillMode: Image.PreserveAspectFit
    }

    // turn signals flank the tachometer on the header centre line (y 52), symmetric about its centre (960 +/- 265),
    // well clear of the tach ring; no debounce, they follow the car's own flasher
    Telltale { x: 695 - width / 2;  y: 52 - height / 2; height: 38; icon: "turn_left";  color: idRoot.isoGreen; delay: 0; active: !!idRoot.v("light_left") }
    Telltale { x: 1225 - width / 2; y: 52 - height / 2; height: 38; icon: "turn_right"; color: idRoot.isoGreen; delay: 0; active: !!idRoot.v("light_right") }


    WelcomeSequence { }     // ring light-up, needle sweep, lamp check

    PropertyAnimation {
                id: fadeInAnimation
                target: idFirstMainItem
                property: "opacity"  // 要动画的属性
                from: 0              // 起始透明度
                to: 1                // 目标透明度
                duration: 450        // 动画持续时间（毫秒）
                running: false       // 初始不运行，由按钮控制
                loops: 1             // 只执行一次
            }



    Keys.onUpPressed: {
        console.log("onUpPressed")
        if (qbridge.menu_level === 0)
            idRightDial.cyclePage()     // Info <-> Telemetry
    }

    Keys.onDownPressed: {
        console.log("onDownPressed")
        // Down = CarPlay layout (LinkMainItems, layout 2; vendor layout 1 skipped). Up flips the right dial page.
        if (qbridge.menu_level === 0) {
            idRoot.autoCarplay = false      // a manual choice wins over the ZlinkState auto switch (main.qml)
            qbridge.layout = 2
        }
    }

    Keys.onEnterPressed: {
        // OK: dismiss the warning message and the left-dial tip pop-up (both in one press, e.g. door open);
        // with neither up it opens the menu
        var card = qbridge.menu_level === 0 && idRoot.warnAck()
        var tip = idLeftDial.dismissTip()
        if (!card && !tip && qbridge.menu_level === 0) qbridge.menu_level = 1
    }
    // long OK: ends Test Mode when it is on (menu closed), else dismiss only
    Keys.onTabPressed: {
        if (qbridge.menu_level === 0 && idRoot.testMode) { idRoot.testMode = false; return }
        if (qbridge.menu_level === 0) idRoot.warnAck(); idLeftDial.dismissTip()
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
    D{i:0;formeditorColor:"#000000";formeditorZoom:1.25}
}
##^##*/
