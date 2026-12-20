import QtQuick 2.0

// One menu category: a DialMenuList of its pages (row 0 = Back), or the open page. An item with act instead of page
// runs on OK in place (no extra page); its label stays and its done text shows in the value column for 2 s.
// An item with toggle flips that idRoot bool on OK; the value column shows On / Off.
// cat comes from the parent container (DialMenu.qml) before this file's id_sub shadows it.
Item {
    width: 490
    height: 490
    id: id_sub
    readonly property var cat: parent && parent.parent ? parent.parent.cats[parent.parent.show_index] : null
    property var up: parent ? parent.parent : null      // the container that opened this category
    property int show_index: typeof leftDial !== "undefined" ? leftDial.memRow : 1
    property bool show_menu: typeof leftDial !== "undefined" ? !leftDial.memInPage : true
    onShow_indexChanged: if (typeof leftDial !== "undefined") leftDial.memRow = show_index
    onShow_menuChanged: if (typeof leftDial !== "undefined") leftDial.memInPage = !show_menu
    property int doneRow: -1
    function back() { show_menu = true }
    function run(act) {
        if (act === "tripReset") qbridge.tripClear(0)    // trip A, as the vendor's trip page did
    }
    Timer { id: doneTimer; interval: 2000; onTriggered: id_sub.doneRow = -1 }

    Loader {    // category list
        active: id_sub.show_menu
        focus: active
        anchors.centerIn: parent
        sourceComponent: listComp
    }
    Loader {    // open page
        active: !id_sub.show_menu
        focus: active
        anchors.centerIn: parent
        source: active && id_sub.cat ? id_sub.cat.items[id_sub.show_index - 1].page : ""
    }

    Component {
        id: listComp
        DialMenuList {
            title: id_sub.cat.t
            model: {
                var a = [qsTranslate("DialMainMenu", "Back")]
                for (var i = 0; i < id_sub.cat.items.length; i++) a.push(id_sub.cat.items[i].t)
                return a
            }
            values: {   // "›" = opens a page; an act row shows its done text in the accent colour
                var a = [""]
                for (var i = 0; i < id_sub.cat.items.length; i++) {
                    var it = id_sub.cat.items[i]
                    if (it.toggle) a.push(idRoot[it.toggle] ? qsTr("On") : qsTr("Off"))
                    else a.push(it.page ? "›" : (i + 1 === id_sub.doneRow ? "<font color='" + accent + "'>" + it.done + "</font>" : ""))
                }
                return a
            }
            onEntered: {
                if (currentIndex === 0) { id_sub.up.back(); return }
                var it = id_sub.cat.items[currentIndex - 1]
                if (it.toggle) { idRoot[it.toggle] = !idRoot[it.toggle]; return }
                if (it.act) { id_sub.doneRow = currentIndex; doneTimer.restart(); id_sub.run(it.act); return }
                id_sub.show_index = currentIndex
                id_sub.show_menu = false
            }
            Component.onCompleted: {
                forceActiveFocus();
                currentIndex = id_sub.show_index
            }
        }
    }
}
