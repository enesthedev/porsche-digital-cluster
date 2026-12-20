import QtQuick 2.0

// Display > Brightness: Back | Day | Night. OK on Day / Night starts editing (Up / Down change it live), OK again ends.
// Long OK ends the edit, or leaves the page. qbridge.brightness_set_status tells the MCU which level to preview (0 none, 1 day, 2 night), as the vendor page did.
DialMenuList {
    id: page
    property int step: 5                    // % per press; the device clamps to 2..100 as before
    function pct(v) { return qsTr("%1%").arg(v === undefined ? "--" : Math.round(v)) }    // TR: %70

    title: qsTr("Brightness")
    model: [qsTranslate("DialMainMenu", "Back"), qsTr("Day"), qsTr("Night")]
    values: ["", pct(qbridge.config_brightness_day), pct(qbridge.config_brightness_night)]
    levels: [-1, qbridge.config_brightness_day || 0, qbridge.config_brightness_night || 0]

    onCurrentIndexChanged: qbridge.brightness_set_status = currentIndex
    onAdjust: {
        var k = currentIndex === 1 ? "config_brightness_day" : "config_brightness_night"
        qbridge[k] = Math.max(2, Math.min(100, (qbridge[k] || 0) + dir * step))
    }
    onEntered: {
        if (currentIndex === 0) { qbridge.brightness_set_status = 0; id_sub.back(); return }
        editing = !editing
    }
    longOkCustom: true
    onLongOk: editing ? editing = false : back()
    Component.onCompleted: forceActiveFocus()
    Component.onDestruction: qbridge.brightness_set_status = 0     // also when a tip pop-up or the idle timeout ends the page
}
