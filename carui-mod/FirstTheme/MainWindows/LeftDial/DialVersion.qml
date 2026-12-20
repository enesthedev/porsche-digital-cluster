import QtQuick 2.0

// Service > Software Version: our UI build, then the vendor's MPU (main processor) and MCU (car-side controller).
DialMenuList {
    readonly property string uiVersion: "1.0.18"     // semver: bump patch on every deploy
    title: qsTr("Software Version")
    pageMode: true                                  // info only: the cursor stays on Back
    model: [qsTranslate("DialMainMenu", "Back"), qsTr("Interface"), qsTr("Main Processor (MPU)"), qsTr("Vehicle Controller (MCU)")]
    values: ["", uiVersion, qbridge.mpu_version || "--", qbridge.mcu_version || "--"]
    onEntered: if (currentIndex === 0) id_sub.back()
    Component.onCompleted: forceActiveFocus()
}
