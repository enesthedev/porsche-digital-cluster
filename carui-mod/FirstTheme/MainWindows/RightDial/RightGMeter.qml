import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../../../js/qwcommon.js" as Qw

Item {
    width: 491
    height: 490
//    Image {
//        id: image
//        x: 0
//        y: 0
//        width: 491
//        height: 490
//        source: "qrc:/FirstTheme/MainWindows/image/right_dail_bg.png"
//        fillMode: Image.PreserveAspectFit
//    }
        Image {
            id: image1
            x: 107
            y: 106
            width: 279
            height: 278
            fillMode: Image.PreserveAspectFit
            source: "../image/gsensor_bg.png"

            Image {
                id: image2
                x: 126
                y: 121
                width: 33
                height: 34
                fillMode: Image.PreserveAspectFit
                source: "../image/gsensor_blue.png"
            }
        }






    Text {
        id: text_v1
        x: 81
        y: 225
        width: 65
        height: 34
        color: "#f5f3f3"
        text: "0.0"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 44
        font.family: idRoot.fontMedium
    }

    Text {
        id: text_v2
        x: 215
        y: 88
        width: 63
        height: 34
        color: "#f5f3f3"
        text: "0.0"
        horizontalAlignment: Text.AlignLeft
        font.pixelSize: 44
        font.family: idRoot.fontMedium
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_v3
        x: 215
        y: 354
        width: 64
        height: 34
        color: "#f5f3f3"
        text: "0.0"
        horizontalAlignment: Text.AlignLeft
        font.pixelSize: 44
        font.family: idRoot.fontMedium
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: text_v4
        x: 359
        y: 223
        width: 62
        height: 34
        color: "#f5f3f3"
        text: "0.0"
        horizontalAlignment: Text.AlignLeft
        font.pixelSize: 44
        font.family: idRoot.fontMedium
        verticalAlignment: Text.AlignVCenter
    }



}



/*##^##
Designer {
    D{i:0;formeditorColor:"#000000";formeditorZoom:0.75}D{i:1;locked:true}
}
##^##*/
