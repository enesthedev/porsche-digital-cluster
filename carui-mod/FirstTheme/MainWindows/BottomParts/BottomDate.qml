import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 300
    height: 85

    Timer
    {
        running: true
        interval: 500
        repeat: true
        onTriggered:
        {
            text_date.text = Qt.formatDateTime(new Date(), Qw.get_date_format_str())
        }
    }
    Text {
        id: text_date
        x: 70
        y: 26
        width: 198
        height: 34
        color: "#ffffff"
        text: ""
        font.pixelSize: 32
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.bold: false
    }

}

/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:0.66}
}
##^##*/
