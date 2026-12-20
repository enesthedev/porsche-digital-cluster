import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 361
    height: 260
    property int  warning_id: 0

    Image {
        id: image1
        x: 126
        y: 18
        width: 77
        height: 62
        //source: "qrc:/Images/FirstTheme/MainWindows/icon/child_lock.png"
        source: Qw.tips_ico[warning_id]
        fillMode: Image.PreserveAspectFit
    }

    Text {
        x: 46
        y: 96
        width: 273
        height: 126
        color: "#ffffff"
        text: Qw.tips_text[warning_id]
        font.pixelSize: 27
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.bold: false
        wrapMode: Text.WordWrap
        fontSizeMode: Text.Fit
    }
}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50"}
}
##^##*/
