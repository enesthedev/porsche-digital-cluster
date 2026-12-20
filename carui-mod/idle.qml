import QtQuick 2.12
import QtGraphicalEffects 1.0
import "./js/qwcommon.js" as Qw

// Startup: PORSCHE wordmark on black (same art as the bootloader logo, so the hand-off is seamless),
// fades in, a soft light sweeps across the letters, then the dashboard takes over.
Item {
    id: item1
    width: 1920
    height: 720
    property bool start: true

    Rectangle { anchors.fill: parent; color: "#000000" }

    Item {
        id: mark
        width: 760
        height: 53
        anchors.centerIn: parent
        opacity: 0
        scale: 0.97

        Image {
            id: word
            anchors.fill: parent
            source: "oem/porsche-wordmark.png"
            smooth: true
            mipmap: true
        }

        // light band that travels across, visible only inside the letters
        Item {
            id: sweepSrc
            anchors.fill: parent
            visible: false
            Rectangle {
                id: band
                width: 220
                height: parent.height * 3
                anchors.verticalCenter: parent.verticalCenter
                x: -width
                rotation: 18
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#00ffffff" }
                    GradientStop { position: 0.5; color: "#ffffffff" }
                    GradientStop { position: 1.0; color: "#00ffffff" }
                }
            }
        }
        OpacityMask {
            anchors.fill: parent
            source: sweepSrc
            maskSource: word
        }
    }

    // thin hairline under the wordmark that draws out from the centre
    Rectangle {
        id: line
        anchors.horizontalCenter: parent.horizontalCenter
        y: mark.y + mark.height + 34
        height: 1
        width: 0
        color: "#55ffffff"
    }

    SequentialAnimation {
        id: imageAnimation
        ParallelAnimation {
            NumberAnimation { target: mark; property: "opacity"; to: 0.82; duration: 900; easing.type: Easing.OutCubic }
            NumberAnimation { target: mark; property: "scale"; to: 1.0; duration: 1400; easing.type: Easing.OutCubic }
            NumberAnimation { target: line; property: "width"; to: 520; duration: 1100; easing.type: Easing.OutCubic }
        }
        NumberAnimation { target: band; property: "x"; to: 760; duration: 800; easing.type: Easing.InOutQuad }
        PauseAnimation { duration: 250 }
        // key-off idle screen (not boot): keep the wordmark up instead of fading out
        ScriptAction { script: if (!idRoot.bootlogo) imageAnimation.stop() }
        ParallelAnimation {
            NumberAnimation { target: mark; property: "opacity"; to: 0; duration: 400; easing.type: Easing.InCubic }
            NumberAnimation { target: line; property: "opacity"; to: 0; duration: 400 }
        }
        onFinished: idRoot.bootlogo = false
    }

    Component.onCompleted: imageAnimation.start()
}
