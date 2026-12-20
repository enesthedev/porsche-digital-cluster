import QtQuick 2.0

Item {
    width: 337
    height: 299
    rotation: 0
    property int  iv: qbridge.fuel_level

//    Image {
//        id: bg
//        anchors.fill: parent
//        source: "../../../Images/FirstTheme/MainWindows/rpm/mid_bg.png"
//    }


    Text {
        id: text_0
        x: 51
        y: 125
        height: 25
        width: 18
        color: "#ffffff"
        text:"0"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        anchors.rightMargin: 0
        font.pixelSize: 22
        font.family: idRoot.fontRegular
    }

    Image {
        id: ico
        x: 149
        y: 111
        source:qbridge.fuel_low_warning?"../../../Images/FirstTheme/MainWindows/rpm/fuel_ico_yellow.png" :"../../../Images/FirstTheme/MainWindows/rpm/fuel_ico.png"
    }

    Image {
        id: line
        x: 53
        y: 151
        width: 220
        height: 4
        source: qbridge.fuel_low_warning?"../../../Images/FirstTheme/MainWindows/rpm/fuel_line_red.png":"../../../Images/FirstTheme/MainWindows/rpm/fuel_line.png"
    }


    function get_25(ix)
    {
        if(ix>25)
            return 25

        if(ix<0)
            return 0

        return ix;
    }


    Row {
            spacing: 0  // 子项之间的间距为0像素
            x:55
            y:158

            FuelPart{
                percent: get_25(iv)
                red:qbridge.fuel_low_warning
            }

            FuelPart{
                percent: get_25(iv-25)
                red:qbridge.fuel_low_warning
            }

            FuelPart{
                percent: get_25(iv-50)
                red:qbridge.fuel_low_warning
            }

            FuelPart{
                percent: get_25(iv-75)
                red:qbridge.fuel_low_warning
            }
    }

        Text {
            id: text_1
            x: 245
            y: 125
            width: 29
            height: 25
            color: "#ffffff"
            text: "1/1"
            font.pixelSize: 22
            font.family: idRoot.fontRegular
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            anchors.rightMargin: 0
        }

}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:1.66}D{i:9}
}
##^##*/
