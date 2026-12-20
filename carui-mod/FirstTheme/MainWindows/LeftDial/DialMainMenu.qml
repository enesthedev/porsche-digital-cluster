import QtQuick 2.0

DialMenuList {
    title: qsTr("Main Menu")
    model: {
        var a = [qsTr("Close")]
        for (var i = 1; i < id_sub.cats.length; i++) a.push(id_sub.cats[i].t)
        return a
    }
    values: { var a = [""]; for (var i = 1; i < id_sub.cats.length; i++) a.push("›"); return a }

    onEntered: {
        // close after this key event: closing now destroys the menu mid-event, the OK press then reaches the
        // main screen's OK handler, which reopens the menu
        if (currentIndex === 0) { Qt.callLater(function() { qbridge.menu_level = 0 }); return }
        id_sub.show_index = currentIndex
        id_sub.show_menu = false
    }

    Component.onCompleted: {
        forceActiveFocus();
        currentIndex = id_sub.show_index
    }
}
