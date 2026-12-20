import QtQuick 2.0
import Qt.labs.settings 1.1
import "../LeftDial"
import "../../../js/qwcommon.js" as Qw

Item {
    id: right_dial
    width: 491
    height: 490
    property bool bg2: false
    // 0 = clock / voltage / outside temperature (layout 0 look), 1 = date + temperature bars, 2 = G meter
    property int page: bg2 ? 1 : 0
    // layout 0 only: page the driver picked (Up key on the main screen, or Settings > Right Dial). 0 = Info, 1 = Telemetry
    property int userPage: 0
    property int shownPage: 0
    readonly property var userPages: ["RightInfo.qml", "RightTelemetry.qml"]
    function cyclePage() { userPage = (userPage + 1) % userPages.length }
    onUserPageChanged: pageFade.restart()
    Settings {
        fileName: "/mnt/UDISK/PorscheUI.ini"
        category: "rightdial"
        property alias page: right_dial.userPage
    }
    readonly property color accent: (typeof idRoot !== "undefined" && idRoot.themeColor) ? idRoot.themeColor : "#d81b8c"

    Image {
        id: image
        x: 0
        y: 0
        width: 491
        height: 490
        visible: bg2
        source: bg2 ? "qrc:/FirstTheme/MainWindows/image/dial_bg2.png" : ""
        fillMode: Image.PreserveAspectFit
    }

    DialFace { visible: !bg2 }

    Loader{
        id: pageLoader
        focus: true // 关键设置，加载qml按键功能才有效
        anchors.centerIn: parent
        source: bg2 ? ["RightInfo.qml", "RightBarInfo.qml", "RightGMeter.qml"][right_dial.page]
                    : right_dial.userPages[right_dial.shownPage] || "RightInfo.qml"

        onLoaded: console.log("Controler loader ok:")
      }

    SequentialAnimation {   // short crossfade when the page changes
        id: pageFade
        NumberAnimation { target: pageLoader; property: "opacity"; to: 0; duration: 140 }
        ScriptAction { script: right_dial.shownPage = right_dial.userPage }
        NumberAnimation { target: pageLoader; property: "opacity"; to: 1; duration: 220 }
    }

}
