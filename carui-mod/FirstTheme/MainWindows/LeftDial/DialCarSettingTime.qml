import QtQuick 2.0

// Settings > Date & Time: Back | Time Format [24 h / 12 h] | Date (dd.mm.yyyy) | Time.
// OK on Date / Time starts editing the first field (Up / Down change it, the active field is underlined), OK moves to
// the next field and, after the last one, writes the clock to the MCU. Long OK (Key_Tab) cancels the edit without
// writing, or leaves the page when nothing is being edited.
DialMenuList {
    id: page
    property var t: [0, 0, 0, 0, 0]          // year, month, day, hour, minute
    property int field: -1                  // index into t being edited, -1 = none
    readonly property var dateOrder: [2, 1, 0]   // edit order on the Date row: day, month, year
    readonly property var lo: [2025, 1, 1, 0, 0]
    function hi(i) { return [2050, 12, new Date(t[0], t[1], 0).getDate(), 23, 59][i] }
    function two(n) { return n < 10 ? "0" + n : "" + n }
    function f(i, s) { return field < 0 ? s : (field === i ? "<u>" + s + "</u>" : "<font color='#8b8e96'>" + s + "</font>") }
    function load() {
        var n = new Date()
        t = [Math.max(2025, n.getFullYear()), n.getMonth() + 1, n.getDate(), n.getHours(), n.getMinutes()]
    }
    function ok() {
        if (currentIndex === 0) { id_sub.back(); return }
        if (currentIndex === 1) { qbridge.timeformat_24h = !qbridge.timeformat_24h; return }
        var order = currentIndex === 2 ? dateOrder : [3, 4]
        if (field < 0) { load(); field = order[0]; return }
        var k = order.indexOf(field)
        if (k < order.length - 1) { field = order[k + 1]; return }
        field = -1
        qbridge.emit_sig_update_mcu_rtc(t[0], t[1], t[2], t[3], t[4], 5)
    }

    title: qsTr("Date & Time")
    model: [qsTranslate("DialMainMenu", "Back"), qsTr("Time Format"), qsTr("Date"), qsTr("Time")]
    values: ["", qbridge.timeformat_24h ? qsTr("24 h") : qsTr("12 h"),
             f(2, two(t[2])) + "." + f(1, two(t[1])) + "." + f(0, t[0]),
             // the clock's own format (RightInfo / LinkMainItems); editing always uses 24 h fields
             field < 0 && !qbridge.timeformat_24h ? Qt.formatDateTime(new Date(2000, 0, 1, t[3], t[4]), "h:mm AP")
                                                  : f(3, two(t[3])) + ":" + f(4, two(t[4]))]
    editing: field >= 0
    onAdjust: {
        var a = t.slice(), h = hi(field)
        a[field] = a[field] + dir > h ? lo[field] : (a[field] + dir < lo[field] ? h : a[field] + dir)   // wraps
        a[2] = Math.min(a[2], new Date(a[0], a[1], 0).getDate())
        t = a
    }
    onEntered: ok()
    longOkCustom: true
    onLongOk: if (field >= 0) { field = -1; load() } else back()
    Timer { interval: 1000; repeat: true; running: page.field < 0; onTriggered: page.load() }
    Component.onCompleted: { load(); forceActiveFocus() }
}
