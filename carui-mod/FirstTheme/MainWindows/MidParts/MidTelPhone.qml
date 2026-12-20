import QtQuick 2.0

Item {
    width: 490
    height: 490
    rotation: 0

    property var sig_icos:[
        "",
        "qrc:/Images/FirstTheme/MainWindows/middle/phone/1.png",
        "qrc:/Images/FirstTheme/MainWindows/middle/phone/2.png",
        "qrc:/Images/FirstTheme/MainWindows/middle/phone/3.png",
        "qrc:/Images/FirstTheme/MainWindows/middle/phone/4.png",
        "qrc:/Images/FirstTheme/MainWindows/middle/phone/5.png"
    ]


    Text {
        id: text_1
        x: 169
        y: 152
        width: 420
        height: 36
        color: "#fcf8f8"
        text: qbridge.media_line_1
        font.pixelSize: 30
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        anchors.horizontalCenterOffset: 0
        anchors.horizontalCenter: parent.horizontalCenter
    }


    Rectangle {
        id: rectangle
        x: 30
        y: 204
        width: 400
        height: 4
        color: "#767e88"
        radius: 2
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Text {
        id: text_2
        x: 8
        y: 232
        width: 420
        height: 36
        color: "#fcf8f8"
        text: qbridge.media_line_2
        //text: "----"
        font.pixelSize: 30
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        anchors.horizontalCenterOffset: 0
        anchors.horizontalCenter: parent.horizontalCenter
    }



    Image {
        id: image
        x: 128
        y: 277
        width: 72
        height: 45
        source:{
            if(qbridge.phone_ico)
                return "qrc:/Images/FirstTheme/MainWindows/middle/phone/dialing.png"
            else
                return ""

        }

        fillMode: Image.PreserveAspectFit
    }

    Image {
        id: image1
        x: 238
        y: 271
        width: 78
        height: 59
        source: sig_icos[qbridge.phone_signal]  //qbridge.phone_signal
        fillMode: Image.PreserveAspectFit
    }
}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50"}
}
##^##*/
