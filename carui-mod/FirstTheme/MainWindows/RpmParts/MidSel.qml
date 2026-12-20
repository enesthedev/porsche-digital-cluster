import QtQuick 2.0

Item {
    width: 337
    height: 299
    property int cur: 0
    property bool nview: false

    function get_source()
    {

        if(nview)
            return "./MidGear.qml";

        if(qbridge.door_left_front||qbridge.door_left_rear||qbridge.door_right_front||qbridge.door_right_rear||qbridge.rear_tail_box||qbridge.door_hood)
            return "./MidDoor.qml";


        switch(cur)
        {

        case 0:
            return "./MidFuel.qml";

        default:
            console.error("mid_sel error",cur)
            return "";
        }
    }

    Loader{
        source: get_source()
        //onLoaded: console.log("bottom item loader ok: ")
    }

}

/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50";formeditorZoom:0.66}
}
##^##*/
