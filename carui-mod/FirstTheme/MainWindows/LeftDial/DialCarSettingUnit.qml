import QtQuick 2.0

// Settings > Units: Back | Speed [km/h | mph] | Temperature [°C | °F]. OK toggles the row.
DialMenuList {
    title: qsTr("Units")
    model: [qsTranslate("DialMainMenu", "Back"), qsTr("Speed"), qsTr("Temperature")]
    values: ["", qbridge.unit_km ? "km/h" : "mph", qbridge.unit_temprature ? "°F" : "°C"]
    onEntered: {
        if (currentIndex === 0) id_sub.back()
        else if (currentIndex === 1) qbridge.unit_km = !qbridge.unit_km
        else qbridge.unit_temprature = !qbridge.unit_temprature
    }
    Component.onCompleted: forceActiveFocus()
}
