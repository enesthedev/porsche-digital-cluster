import QtQuick 2.0

Item {
    property int percent: 0
    property bool red: false
    property int  unit: 30
    height: 12
    BorderImage {
        id: img1
        source: red?"../../Images/FirstTheme/MainWindows/rpm/fuel_red.png":"../../Images/FirstTheme/MainWindows/rpm/fuel_white.png"
        height: parent.height
        anchors.leftMargin: 0
        width: parent.width*percent/unit
        anchors.left: parent.left
    }
    BorderImage {
        id: img2
        source: red?"../../Images/FirstTheme/MainWindows/rpm/fuel_lred.png":"../../Images/FirstTheme/MainWindows/rpm/fuel_gray.png"
        height: parent.height
        anchors.right: parent.right
        anchors.rightMargin: 0
        width: parent.width-img1.width
    }
}



/*##^##
Designer {
    D{i:0;formeditorZoom:1.66}
}
##^##*/
