import QtQuick 2.0
import QtQuick.Layouts 1.0
import "../../js/qwcommon.js" as Qw

Item {
    id: item1
    width: 198
    height: 140
    visible: qbridge.belt_show
    BorderImage {
        width: 198
        height: 140
        source: "image/belt_bg.png"
    }

//    BorderImage {
    //        id: bm_belt_f1
//        x: 0
//        y: 14
//        width: 40
//        height: 41
//        visible: qbridge.belt_show
//        source: Qw.belt_ico[qbridge.belt_fl]
//    }

    BorderImage {
        id: bm_belt_f2
        x: 78
        y: 29
        width: 38
        height: 45
        visible: qbridge.belt_show
        source: Qw.belt_ico[qbridge.belt_fr]
    }

    BorderImage {
            id: bm_belt_r1
            x: 37
            y: 88
            width: 38
            height: 45
            source: Qw.belt_ico[qbridge.belt_rl]
            visible: false   // 955: no rear belt sensors
        }

        BorderImage {
            id: bm_belt_r2
            x: 78
            y: 88
            width: 38
            height: 45
            source: Qw.belt_ico[qbridge.belt_rm]
            visible: false   // 955: no rear belt sensors
        }

        BorderImage {
            id: bm_belt_r3
            x: 119
            y: 88
            width: 38
            height: 45
            source: Qw.belt_ico[qbridge.belt_rr]
            visible: false   // 955: no rear belt sensors
        }



}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:4}
}
##^##*/
