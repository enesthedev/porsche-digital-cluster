import QtQuick 2.0

Item {
    width: 269
    height: 111
    rotation: 0
    property int  iv: idRoot.coolant
    property bool bwarning: idRoot.coolant>120





    Image {
        id: ico
        x: 6
        y: 8
        width: 34
        height: 31
        source:bwarning?"../../Images/FirstTheme/MainWindows/water_temp_red.png" :"../../Images/FirstTheme/MainWindows/water_temp.png"
        //source:"../../Images/FirstTheme/MainWindows/water_temp.png"
    }

    Text {
        id: text_temperatur_unit
        x: 237
        y: 18
        height: 22
        width: 33
        color: idRoot.fontUnitColor
        text:"℃"
        anchors.right: parent.right
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        anchors.rightMargin: -1
        font.pixelSize: 20
        font.family: idRoot.fontMedium
        font.letterSpacing: 0.5
    }


    function get_unit(unit,ix)
    {
        if(ix>unit)
            return unit

        if(ix<0)
            return 0

        return ix;
    }


    Row {
            spacing: 0  // 子项之间的间距为0像素
            x:2
            y:50

            WaterPart{
                width: 33
                unit: 10
                percent: get_unit(10,iv-50)
                red:bwarning
            }

            WaterPart{
                width: 66
                unit: 30
                percent: get_unit(30,iv-60)
                red:bwarning
            }

            WaterPart{
                width: 66
                unit: 30
                percent: get_unit(30,iv-90)
                red:bwarning
            }

            WaterPart{
                width: 66
                unit: 30
                percent: get_unit(30,iv-120)
                red:bwarning
            }

            WaterPart{
                width: 33
                unit: 10
                percent: get_unit(10,iv-150)
                red:bwarning
            }
    }


        Text {
            id: text_0
            x: 22
            y: 66
            height: 25
            width: 28
            color: "#ffffff"
            text:"60"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            anchors.rightMargin: 0
            font.pixelSize: 22
            font.family: idRoot.fontRegular
        }

        Text {
            id: text_1
            x: 221
            y: 66
            width: 29
            height: 25
            color: "#ffffff"
            text: "150"
            font.pixelSize: 22
            font.family: idRoot.fontRegular
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            anchors.rightMargin: 0
        }

        Text {
            id: text_2
            x: 88
            y: 66
            width: 28
            height: 25
            color: "#ffffff"
            text: "90"
            font.pixelSize: 22
            font.family: idRoot.fontRegular
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            anchors.rightMargin: 0
        }

        Text {
            id: text_3
            x: 155
            y: 66
            width: 28
            height: 25
            color: "#ffffff"
            text: "120"
            font.pixelSize: 22
            font.family: idRoot.fontRegular
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            anchors.rightMargin: 0
        }

}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:1.66}D{i:10}D{i:11}
}
##^##*/
