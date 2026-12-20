import QtQuick 2.0

// Connectivity > Screen Mirroring: source shown on the CarPlay screen (layout 2); the caption under the rows says so.
DialMenuList {
    title: qsTr("Screen Mirroring")
    model: [qsTranslate("DialMainMenu", "Back"), "HDMI", "CarPlay"]
    values: [""]
    checkedIndex: qbridge.is_carplay_view ? 2 : 1
    onEntered: {
        if (currentIndex === 0) id_sub.back()
        else qbridge.is_carplay_view = currentIndex === 2
    }
    Component.onCompleted: forceActiveFocus()

    Text {
        x: 95; y: 136 + 3 * rowHeight + 14; width: 300; height: 30
        text: qsTr("Picture on the CarPlay screen")
        color: "#8b8e96"
        font.family: idRoot.fontRegular
        font.pixelSize: 20
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 15
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
