import QtQuick 2.0

Item {
    width: 300
    height: 85

    function get_source()
    {
        //qbridge.bottom_sel=5
        switch(qbridge.bottom_sel)
        {

        case 0:
            return "BottomDate.qml";

        case 1:
            return "BottomTrip.qml";

        case 2:
            return "BottomSpeed.qml";

        case 3:
            return "BottomFuel.qml";


       //insert fuel total

        case 4:
            return "BottomRange.qml";

        case 5:
            return "BottomAlevel.qml";

        case 6:
            return "";

        default:
            console.error("bottom_sel error",qbridge.bottom_sel)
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
