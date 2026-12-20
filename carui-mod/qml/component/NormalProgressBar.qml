import QtQuick 2.12
import QtQuick.Controls 2.12
Item {
    id: r
    property int percent: 0
    property bool is_selected: false

    //文字
    property string text: String("%1%").arg(percent)

    Text {
        id: t
        visible: enabled
        text: r.text
        font.family: idRoot.fontRegular
        color: is_selected?"#ffffff":Qt.darker("#ffffff")
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
    }


    Rectangle {                             //背景
        id: back
        anchors.left: parent.left
        anchors.right: t.left
        anchors.rightMargin: 4
        height: parent.height
        color: is_selected?"#555555":Qt.darker("#555555")
        Rectangle {                         //前景
            id: front
            width: percent / 100 * parent.width
            height: parent.height
            color: is_selected?"#ffffff":Qt.darker("#ffffff")
        }
    }
}
