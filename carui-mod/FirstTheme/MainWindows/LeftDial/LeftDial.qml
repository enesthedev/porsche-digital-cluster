import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    id: leftDial
    width: 490
    height: 490
    property bool bg2: false

    // menu place (DialMenu / DialCategory read and write it), kept while a tip pop-up replaces the menu
    property int memCat: 1
    property bool memInCat: false
    property int memRow: 1
    property bool memInPage: false
    // menu idle timeout: closes the menu 20 s after the last wheel key (DialMenuList calls menuTouch on every key)
    function menuTouch() { menuIdle.restart() }
    Timer { id: menuIdle; interval: 20000; running: qbridge.menu_level > 0; onTriggered: qbridge.menu_level = 0 }
    // tip pop-ups (tip_ico_index): OK / long OK hides the one showing (dismissTip, called by the main screen's key
    // handler); a different tip, or the same one after it cleared, shows again
    property int tipHidden: 0
    function tipShowing() {
        var t = qbridge.tip_ico_index
        return t > 0 && t !== 17 && t !== tipHidden && !tipCovered(t)
    }
    function dismissTip() {
        if (!tipShowing()) return false
        tipHidden = qbridge.tip_ico_index
        return true
    }
    Connections {
        target: qbridge
        onTip_ico_indexChanged: leftDial.tipHidden = 0
        onMenu_levelChanged: if (qbridge.menu_level === 0) { leftDial.memCat = 1; leftDial.memInCat = false; leftDial.memRow = 1; leftDial.memInPage = false }
    }

    // vendor tip indices (Qw.tips_text) that main.qml's own warning queue announces from the same signal
    function tipCovered(t)
    {
        switch(t) {
        case 19: return !!qbridge.fuel_low_warning
        case 25: return !!qbridge.engine_fault
        case 26: return !!qbridge.air_bag_warning
        case 27: return !!qbridge.eps_warning
        case 28: return !!qbridge.coolant_low_warning
        case 29: return !!qbridge.brake_system_warning
        case 30: return !!qbridge.abs_warning
        case 31: return !!qbridge.bat_fault
        case 32: case 33: case 34: return qbridge.engine_oil_low > 0
        case 35: return !!qbridge.oil_service
        }
        return false
    }

    function get_left_source()
    {

        if(qbridge.mcu_ota)
            return  "../MidParts/MidMcuOta.qml"

        if(!qbridge.device_active)
            return "../MidParts/MidWarning.qml"

        if(qbridge.bt_phone_state)
            return  "../MidParts/MidTelPhone.qml"      // vendor pointed at a missing info/MidBtPhone.qml (blank dial)

        if(qbridge.media_type === 2)  //路虎的逻辑
            return  "../MidParts/MidTelPhone.qml"


        // 17 = TPMS: this car has no sensors (tipShowing). tipCovered: the tachometer message slot is already announcing it.
        if(tipShowing())
        {
            if(qbridge.tip_ico_index === 15)
                return "./DialDoor.qml";

            if(qbridge.tip_ico_index === 16)
                return "./DialCarInfoLock.qml";

            if(qbridge.tip_ico_index === 36)
                return "../MidParts/MidTelPhone.qml";

             return "./DialTipIco.qml"
        }

        if(qbridge.menu_level>0)
            return "./DialMenu.qml"

        return "./DialTripShort.qml"
    }

    Image {
        id: image
        anchors.fill: parent
        visible: bg2
        source: bg2 ? "qrc:/FirstTheme/MainWindows/image/dial_bg2.png" : ""
        fillMode: Image.PreserveAspectFit
    }

    DialFace { visible: !bg2 }

    Loader{
        focus: true // 关键设置，加载qml按键功能才有效
        anchors.centerIn: parent
        source:get_left_source()

        Keys.onPressed: {
                    console.log("main key:"+event.key.toString(16))
        }

        onLoaded: console.log("Controler loader ok:")
      }


}



/*##^##
Designer {
    D{i:0;formeditorColor:"#000000"}D{i:1;locked:true}
}
##^##*/
