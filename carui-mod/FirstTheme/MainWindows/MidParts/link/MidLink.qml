import QtQuick 2.0

Item {
    width: 460
    height: 344
    visible: qbridge.ZlinkState != 4 && qbridge.is_carplay_view

    property var urls: [
        "./MidLinkClose.qml",
        "./MidLinkActive.qml",
        "./MidLinkCarPlay.qml",
    ]

    Rectangle{
    anchors.fill: parent
    color: "#000000"

    }

    Loader{
        source: {
            if(qbridge.ZlinkState == 4)//zlink SESSION_STARTED
                return ""
            else
                return urls[qbridge.phone_type]
        }
    }

}

/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:0.9}D{i:2}D{i:3}D{i:4}D{i:5}
}
##^##*/
