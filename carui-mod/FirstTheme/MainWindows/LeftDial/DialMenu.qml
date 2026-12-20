import QtQuick 2.0

// Left-dial menu tree. Every level is a DialMenuList whose row 0 is the back row ("Close" here, "Back" below); the cursor
// opens on row 1 (the wheel has only Up / Down / OK; long OK = back).
// Pages and category lists return with id_sub.back(): id_sub is the nearest container (this file or DialCategory.qml).
//   Main menu (categories only): Close | Vehicle | Display | Connectivity | Settings | Service
// The open category / page is kept in leftDial (LeftDial.qml) so a tip pop-up does not lose the place.
Item {
    width: 490
    height: 490
    id: id_sub
    property int show_index: typeof leftDial !== "undefined" ? leftDial.memCat : 1
    property bool show_menu: typeof leftDial !== "undefined" ? !leftDial.memInCat : true
    onShow_indexChanged: if (typeof leftDial !== "undefined") leftDial.memCat = show_index
    onShow_menuChanged: if (typeof leftDial !== "undefined") { leftDial.memInCat = !show_menu; if (show_menu) { leftDial.memRow = 1; leftDial.memInPage = false } }
    function back() { show_menu = true }

    // [0] is the back row. page = opened directly; items = category list (DialCategory.qml)
    property var cats: [
        null,
        { t: qsTr("Vehicle"), items: [
            { t: qsTr("Reset Trip"), act: "tripReset", done: qsTr("Done") },
            { t: qsTr("Warnings"), page: "./DialCarInfoWarning.qml" },
            { t: qsTr("Differential Locks"), page: "./DialCarInfoLock.qml" } ] },
        { t: qsTr("Display"), items: [
            { t: qsTr("Brightness"), page: "./DialCarSettingBrightness.qml" },
            { t: qsTr("Colours"), page: "./DialCarSettingThemeColor.qml" } ] },
        { t: qsTr("Connectivity"), items: [
            { t: qsTr("Screen Mirroring"), page: "./DialCarSettingScreenCasting.qml" },
            { t: qsTr("Bluetooth Speaker"), page: "./DialCarSettingBtBox.qml" } ] },
        { t: qsTr("Settings"), items: [
            { t: qsTr("Date & Time"), page: "./DialCarSettingTime.qml" },
            { t: qsTr("Units"), page: "./DialCarSettingUnit.qml" },
            { t: qsTr("Language"), page: "./DialCarSettingLanguage.qml" } ] },
        { t: qsTr("Service"), items: [
            { t: qsTr("Software Version"), page: "./DialVersion.qml" },
            { t: qsTr("Test Mode"), toggle: "testMode" } ] }
    ]

    Loader {
        focus: true // 关键设置，加载qml按键功能才有效
        anchors.centerIn: parent
        source: {
            if (show_menu) return "./DialMainMenu.qml"
            var c = cats[show_index]
            return c.page ? c.page : "./DialCategory.qml"
        }
    }
}
