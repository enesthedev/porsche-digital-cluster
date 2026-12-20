import QtQuick 2.0
import QtQuick.Window 2.0
import "MidParts/link"
import "LeftDial"
import "../../js/qwcommon.js" as Qw

// Layout 2: CarPlay / screen mirroring. The phone picture is a native video plane UNDER this window; it shows through
// the transparent opening of mirror_bg.png (main.qml) and mirror_head_bg.png (below), roughly x 400..1520, y 61..562,
// with round cut-outs for the two side dials. Nothing here may draw into that opening except MidLink (the pairing
// page, only while no session runs). Same OEM language as FirstMainItems: left dial = menu / trip (LeftDial), right
// dial = speed, rpm, gear; read-outs in the band under the opening, lamps in the band above it.
Item {
    id: idSecondMainItem
    width: 1920
    height: 720
    rotation: 0
    focus: true

    Image {
        id: bg
        anchors.fill: parent
        source: "qrc:/Images/FirstTheme/MainWindows/mirror_head_bg.png"
    }

    // ---- side dials: vendor place, 2 % smaller so their rings stay clear of the soft edge of the opening ----
    LeftDial {
        id: idLeftDial
        scale: 1.03
        x: 37
        y: 120
    }

    Item {      // right dial: speed (hero), rpm bar, gear; a warning card takes the speed's place
        id: rdial
        scale: 1.03
        x: 1390
        y: 120
        width: 490
        height: 490

        readonly property real rpm: idRoot.v("rpm")
        readonly property int speed: Math.round(Qw.lenth_unit_process(idRoot.v("speed")))
        readonly property bool card: idRoot.warnCard !== ""
        // cold engine: red from 3500 until the oil (else the coolant) reaches 70 C, as on the main tachometer
        readonly property real engineTemp: idRoot.oilTemp > 0 ? idRoot.oilTemp : idRoot.coolant
        readonly property bool cold: engineTemp > 0 && engineTemp < 70
        readonly property real rpmMax: 8000
        readonly property real redFrom: cold ? 3500 : 6750

        DialFace { }

        Item {      // rpm: thin bar, theme accent, red zone, 0..8 under it
            id: rpmBar
            x: 95
            y: 104
            width: 300
            height: 6
            Rectangle { anchors.fill: parent; color: "#2a2c31" }
            Rectangle {
                x: parent.width * rdial.redFrom / rdial.rpmMax
                width: parent.width - x
                height: parent.height
                color: idRoot.isoRed
            }
            Item {
                anchors.fill: parent
                clip: true
                Rectangle {     // moved, not resized (x only)
                    width: parent.width
                    height: parent.height
                    x: parent.width * (Math.min(rdial.rpm, rdial.rpmMax) / rdial.rpmMax - 1)
                    color: idRoot.themeColor
                }
            }
            Repeater {
                model: 9
                Text {
                    x: index * rpmBar.width / 8 - width / 2
                    y: 12
                    width: 20
                    text: index
                    color: index * 1000 >= rdial.redFrom ? idRoot.isoRed : "#8a8d96"
                    font.pixelSize: 17
                    font.family: idRoot.fontMedium
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        Text {      // speed hero
            id: speedHero
            x: 0
            y: 160
            width: rdial.width
            height: 130
            visible: !rdial.card
            text: rdial.speed
            color: "#f4f5f7"
            font.pixelSize: 128
            font.family: idRoot.fontDial
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 0
            y: 292
            width: rdial.width
            visible: !rdial.card
            text: Qw.get_speed_unit()
            color: idRoot.fontUnitColor
            font.pixelSize: 26
            font.family: idRoot.fontMedium
            horizontalAlignment: Text.AlignHCenter
        }

        WarningMessage { x: (rdial.width - width) / 2; y: 146 }

        Row {       // compact speed under the card
            x: (rdial.width - width) / 2
            y: 326
            spacing: 6
            visible: rdial.card
            Text { id: speedSmall; text: rdial.speed; color: "#f4f5f7"; font.pixelSize: 30; font.family: idRoot.fontMedium }
            Text { anchors.baseline: speedSmall.baseline; text: Qw.get_speed_unit(); color: idRoot.fontUnitColor; font.pixelSize: 20; font.family: idRoot.fontMedium }
        }

        GearItem {      // the five letters centred; the gear number hangs to the right
            x: rdial.width / 2 - 5 * 46 / 2
            y: 372
        }
    }

    // ---- band above the opening: exterior lights, turn arrows, clock ----
    LightTelltales { }
    // arrows a little higher than on the main layout: the opening's top edge is at y ~73 there
    Telltale { x: 695 - width / 2;  y: 44 - height / 2; height: 38; icon: "turn_left";  color: idRoot.isoGreen; delay: 0; active: !!idRoot.v("light_left") }
    Telltale { x: 1225 - width / 2; y: 44 - height / 2; height: 38; icon: "turn_right"; color: idRoot.isoGreen; delay: 0; active: !!idRoot.v("light_right") }

    Text {
        id: text_time
        x: 960 - width / 2
        y: 8
        height: 44
        color: "#f4f5f7"
        font.pixelSize: 32
        font.family: idRoot.fontMedium
        verticalAlignment: Text.AlignVCenter
    }
    Timer {
        running: true
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var now = new Date()
            text_time.text = Qt.formatDateTime(now, qbridge.timeformat_24h ? "hh:mm" : "h:mm AP")
            text_date.text = Qt.formatDateTime(now, Qw.get_date_format_str())
        }
    }

    // ---- band under the opening (y 604..644, clear of the open bottoms of the dial rings): outside temp | odo, oil | coolant | range, PARK + date ----
    Row {
        x: 282 - width / 2      // left dial centre
        y: 604
        height: 40
        spacing: 22
        TemperatureItem { }
        Rectangle { y: 9; width: 1; height: 22; color: "#3a3c42" }
        Row {
            height: 40
            spacing: 6
            Text { id: text_odo; height: 40; color: "#f4f5f7"; text: Qw.lenth_unit_process(idRoot.odoKm()).toFixed(0); font.pixelSize: 30; font.family: idRoot.fontMedium; verticalAlignment: Text.AlignVCenter }
            Text { anchors.baseline: text_odo.baseline; color: idRoot.fontUnitColor; text: Qw.get_lenth_unit(); font.pixelSize: 22; font.family: idRoot.fontMedium }
        }
    }

    Row {
        id: centreRow
        x: 960 - width / 2
        y: 604
        height: 40
        spacing: 22
        // one read-out: icon, value, unit; value 0 = no data -> "– –"
        Repeater {
            model: []     // owner: no oil / coolant numbers (the car's coolant value is damped, see WaterTemperatureDial)
            Row {
                height: 40
                spacing: 8
                Icon { y: 6; height: 28; width: Math.round(28 * aspect); loadHeight: 28; name: modelData.i; color: "#b9bdc8" }
                Text { id: tv; height: 40; verticalAlignment: Text.AlignVCenter; color: "#f4f5f7"; font.pixelSize: 30; font.family: idRoot.fontMedium
                       text: modelData.v > 0 ? "" + Qw.temprature_unit_process(modelData.v) : "\u2013 \u2013" }
                Text { anchors.baseline: tv.baseline; visible: modelData.v > 0; color: idRoot.fontUnitColor; text: Qw.get_temprature_unit(); font.pixelSize: 22; font.family: idRoot.fontMedium }
            }
        }
        Row {       // range: amber under 50 km, red under 20 km (idRoot.fuelStage), like the main layout
            height: 40
            spacing: 8
            readonly property color tone: idRoot.fuelStage === 2 ? idRoot.isoRed : (idRoot.fuelStage === 1 ? idRoot.isoAmber : "#f4f5f7")
            Icon { y: 6; height: 28; width: Math.round(28 * aspect); loadHeight: 28; name: "fuel"; color: idRoot.fuelStage > 0 ? parent.tone : "#b9bdc8" }
            Text { id: rv; height: 40; verticalAlignment: Text.AlignVCenter; color: parent.tone; text: Qw.show_endurance_mileage(); font.pixelSize: 30; font.family: idRoot.fontMedium }
            Text { anchors.baseline: rv.baseline; color: idRoot.fuelStage > 0 ? parent.tone : idRoot.fontUnitColor; text: Qw.get_lenth_unit(); font.pixelSize: 22; font.family: idRoot.fontMedium }
        }
    }

    Telltale { x: 1330 - width / 2; y: 624 - height / 2; height: 38; role: "critical"; icon: "handbrake"; color: idRoot.isoRed; active: !!idRoot.v("hand_brake") }

    Text {
        id: text_date
        x: 1635 - width / 2     // right dial centre
        y: 604
        height: 40
        color: idRoot.fontUnitColor
        font.pixelSize: 26
        font.family: idRoot.fontMedium
        verticalAlignment: Text.AlignVCenter
    }

    WarningTelltales {      // second footer row, same rows and sizes as the main layout
        x: 0
        y: 650
    }

    // pairing / status page inside the opening while no mirroring session runs (unchanged geometry)
    MidLink {
        x: 750
        y: 210
        width: 460
        height: 344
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
            idRoot.autoCarplay = false      // manual choice wins over the ZlinkState auto switch (main.qml)
            qbridge.layout=0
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
