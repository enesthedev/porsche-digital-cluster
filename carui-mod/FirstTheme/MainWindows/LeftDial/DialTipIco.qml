import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item  {
    width: 490
    height: 490

    property int  tip: qbridge.tip_ico_index
    readonly property bool chassisTip: tip >= 3 && tip <= 6   // lowering / locked normal / raising / locked highest

//    Image {
//        id: image
//        x: 0
//        y: 0
//        width: 490
//        height: 490
//        source: "../image/left_dial_bg.png"
//        fillMode: Image.PreserveAspectFit
//    }

    Image {
        id: image1
        x: 111
        y: 75
        width: 259
        height: 120
        //source: "qrc:/Images/FirstTheme/MainWindows/icon/child_lock.png"
        source: chassisTip ? "" : Qw.tips_ico[tip]
        visible: !chassisTip
        fillMode: Image.PreserveAspectFit
    }

    ChassisLevel {   // the chassis tips show the ride-height scale instead of an icon
        x: 115
        y: 75
        visible: chassisTip
        level: qbridge.config_chassis_level
        dir: tip === 5 ? 1 : (tip === 3 ? -1 : 0)
    }

    Text {
        x: 85
        y: 224
        width: 316
        height: 181
        color: "#ffffff"
        //text: qsTr("后座儿童安全锁开启")
        text:  Qw.tips_text[tip]
        font.pixelSize: 33
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.bold: false
        wrapMode: Text.WordWrap
    }

}



/*##^##
Designer {
    D{i:0;formeditorColor:"#000000"}
}
##^##*/
