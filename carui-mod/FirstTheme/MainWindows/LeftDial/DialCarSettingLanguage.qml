import QtQuick 2.0

// Settings > Language. Row i (i >= 1) = qbridge.language i - 1 (order fixed by the MCU; main.qml fontLatin reads it).
DialMenuList {
    title: qsTr("Language")
    model: [qsTranslate("DialMainMenu", "Back"), "中文", "繁體中文", "English", "Русский", "Français", "Español",
            "Deutsch", "Türkçe", "Italiano", "Nederlands", "Svenska", "Polski", "العربية", "한국어"]
    values: [""]                // value mode: labels left, active-language dot right
    checkedIndex: qbridge.language + 1
    onEntered: {
        if (currentIndex === 0) id_sub.back()
        else qbridge.language = currentIndex - 1
    }
    Component.onCompleted: {
        forceActiveFocus();
        currentIndex = checkedIndex > 0 ? checkedIndex : 0
    }
}
