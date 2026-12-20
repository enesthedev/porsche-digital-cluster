import QtQuick 2.0

// Connectivity > Bluetooth Speaker: Back | Search for Devices | found speakers ("Connected" on the current one).
// The MCU gives no scan state: "Searching…" shows from OK until new names arrive (15 s at most), then
// "No devices found" if the list is still empty. OK on a speaker shows "Connecting…" until bt_cur_name changes (15 s at most).
// Feedback text is in the accent colour.
DialMenuList {
    id: page
    property var names: qbridge.bt_scan_names || []
    property bool searching: false
    property bool searched: false
    onNamesChanged: searching = false
    Timer { id: scanTimer; interval: 15000; onTriggered: page.searching = false }
    property string connecting: ""          // name being connected
    readonly property string curName: qbridge.bt_cur_name || ""
    onCurNameChanged: connecting = ""
    Timer { id: connTimer; interval: 15000; onTriggered: page.connecting = "" }
    function acc(s) { return "<font color='" + accent + "'>" + s + "</font>" }

    title: qsTr("Bluetooth Speaker")
    model: [qsTranslate("DialMainMenu", "Back"), qsTr("Search for Devices")].concat(names)
    values: {
        var a = ["", searching ? acc(qsTr("Searching…")) : ""]
        for (var i = 0; i < names.length; i++)
            a.push(names[i] === connecting ? acc(qsTr("Connecting…")) : (names[i] === curName ? qsTr("Connected") : ""))
        return a
    }
    onEntered: {
        if (currentIndex === 0) id_sub.back()
        else if (currentIndex === 1) { searching = true; searched = true; scanTimer.restart(); qbridge.bt_speaker_search_start() }
        else {
            var n = names[currentIndex - 2]
            if (n !== curName) { connecting = n; connTimer.restart() }
            qbridge.bt_speaker_select(currentIndex - 2)
        }
    }
    Component.onCompleted: forceActiveFocus()

    Text {      // empty state, in the first device row
        visible: page.searched && !page.searching && page.names.length === 0
        x: 95; y: 136 + 2 * page.rowHeight; width: 300; height: page.rowHeight
        text: qsTr("No devices found")
        color: "#8b8e96"
        font.family: idRoot.fontRegular
        font.pixelSize: 22
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
