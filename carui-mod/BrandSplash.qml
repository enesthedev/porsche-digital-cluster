import QtQuick 2.12

// Start-up brand splash: GTECH Calibration logo on black, fade in, hold, fade out, then idle.qml (PORSCHE wordmark) takes over.
Item {
    width: 1920
    height: 720

    Rectangle { anchors.fill: parent; color: "#000000" }

    Image {
        id: logo
        anchors.centerIn: parent
        width: 640
        height: 165
        source: "oem/brand/gtech-calibration.png"
        smooth: true
        opacity: 0
    }

    SequentialAnimation {
        running: true
        NumberAnimation { target: logo; property: "opacity"; to: 1; duration: 400; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 1200 }
        NumberAnimation { target: logo; property: "opacity"; to: 0; duration: 400; easing.type: Easing.InCubic }
        onFinished: idRoot.brandlogo = false
    }
}
