import QtQuick 2.0

// Porsche Link page while phone mirroring is switched off. Same header as the left-dial menu pages.
Item {
    width: 460
    height: 344

    Text { y: 28; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: qsTr("Porsche Link")
           color: "#8b8e96"; font.pixelSize: 24; font.letterSpacing: 1.5; font.family: idRoot.fontMedium }
    Rectangle { x: (parent.width - width) / 2; y: 72; width: 120; height: 1; color: "#2b2d33" }

    Text {
        y: 150
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: qsTr("Phone connection is off")
        color: "#f4f5f7"
        font.pixelSize: 28
        font.family: idRoot.fontRegular
    }
}
