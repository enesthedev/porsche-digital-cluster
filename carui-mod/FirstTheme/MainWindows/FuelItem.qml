import QtQuick 2.0
import QtQuick.Layouts 1.0
import "../../js/qwcommon.js" as Qw

Item {
    id: item1
    width: 277
    height: 77
    property int level: Math.min(qbridge.fuel_level,80)

    Image {
        id: image_fuel_tank
        x: 68
        y: 14
        width: 42
        height: 24
        fillMode: Image.PreserveAspectFit
        source: "../../Images/FirstTheme/MainWindows/rpm/fuel_tank.png"
    }

    Text {
        id: text_range
        x: 120
        y: 8
        width: 119
        height: 37
        color: "#f5f3f3"
        text: Qw.show_endurance_mileage() +Qw.get_lenth_unit()
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 33
        font.family: idRoot.fontMedium
    }

    Text {
        id: text_fuel_0
        x: 14
        y: 48
        width: 16
        height: 16
        color: "#f5f3f3"
        text: "0"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.bold: false
        font.pixelSize: 15
        font.family: idRoot.fontRegular
    }

    Text {
        id: text_fuel_1
        x: 248
        y: 47
        width: 16
        height: 19
        color: "#f5f3f3"
        text: "1"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 15
        font.family: idRoot.fontMedium
    }


    Image {
        id: image_fuel_bg
        x: 32
        y: 50
        width: 214
        height: 14
        fillMode: Image.PreserveAspectFit
        source: "qrc:/Images/SecondTheme/fuel/fuel_bg.png"
        Rectangle{
            id:rec1
            x:3
            height: 11
            color: level<=20?"#f50000":"#f5f3f3"
            //color: "#f5f3f3"
            //width:parent.width*qbridge.fuel_level/32
            width:{
                if(level<=20)
                    return 52*level/20
                else
                    return 52
            }
        }
        Rectangle{
            x:56
            height: 11
            color: "#f5f3f3"
            //width:parent.width*qbridge.fuel_level/32
            width:{
                if(level<=20)
                    return 0
                else
                    return 155*(level-20)/(80-20)
            }
        }
    }


}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:2}
}
##^##*/
