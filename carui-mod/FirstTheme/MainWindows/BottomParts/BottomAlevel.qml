import QtQuick 2.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 300
    height: 125

    property  var level_imgs:["qrc:/Images/FirstTheme/MainWindows/bottom/0.png",
                "qrc:/Images/FirstTheme/MainWindows/bottom/1.png",
                "qrc:/Images/FirstTheme/MainWindows/bottom/2.png",
                "qrc:/Images/FirstTheme/MainWindows/bottom/3.png",
                "qrc:/Images/FirstTheme/MainWindows/bottom/4.png",
                "qrc:/Images/FirstTheme/MainWindows/bottom/5.png"]
    Image {
         x: 37
         y: 20
         width: 37
         height: 30
         source: "qrc:/Images/FirstTheme/MainWindows/bottom/level_oil.png"
         fillMode: Image.PreserveAspectFit
   }

    Image {
         x: 37
         y: 45
         width: 37
         height: 30
         //source: "qrc:/Images/FirstTheme/MainWindows/bottom/1.png"
         source:level_imgs[qbridge.alevel_oil]
         fillMode: Image.PreserveAspectFit
   }

    Image {
         x: 90
         y: 20
         width: 37
         height: 30
         source: "qrc:/Images/FirstTheme/MainWindows/bottom/level_speed.png"
         fillMode: Image.PreserveAspectFit
   }

    Image {
         x: 90
         y: 45
         width: 37
         height: 30
         //source: "qrc:/Images/FirstTheme/MainWindows/bottom/1.png"
         source:level_imgs[qbridge.alevel_speed]
         fillMode: Image.PreserveAspectFit
   }

    Image {
         x: 140
         y: 20
         width: 37
         height: 30
         source: "qrc:/Images/FirstTheme/MainWindows/bottom/level_brake.png"
         fillMode: Image.PreserveAspectFit
   }

    Image {
         x: 140
         y: 45
         width: 37
         height: 30
         //source: "qrc:/Images/FirstTheme/MainWindows/bottom/1.png"
         source:level_imgs[qbridge.alevel_brake]
         fillMode: Image.PreserveAspectFit
   }


}

/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:2}
}
##^##*/


