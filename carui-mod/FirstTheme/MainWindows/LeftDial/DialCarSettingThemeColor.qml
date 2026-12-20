import QtQuick 2.0

// Display > Colours: list Back | Accent | Dial Rings | Rev Band (swatch = current colour). OK on a colour opens the colour
// strip picker for it: Accent = idRoot.themeColor, Dial Rings = themeColor2 (dial bezels), Rev Band = themeColor3
// (tachometer numeral band). Up / Down move along the strip and apply live (persisted in main.qml); OK or long OK goes back to the list.
Item {
    id: colours
    width: 490
    height: 490
    property int stage: -1          // -1 = list, 0 inner, 1 outer, 2 band
    property int listIndex: 1

    Loader {
        focus: true
        anchors.centerIn: parent
        sourceComponent: colours.stage < 0 ? listComp : pickerComp
        onLoaded: item.forceActiveFocus()
    }

    Component {
        id: listComp
        DialMenuList {
            title: qsTr("Colours")
            model: [qsTranslate("DialMainMenu", "Back"), qsTr("Accent"), qsTr("Dial Rings"), qsTr("Rev Band")]
            values: [""]
            swatches: ["", String(idRoot.themeColor), String(idRoot.themeColor2), String(idRoot.themeColor3)]
            onEntered: {
                if (currentIndex === 0) { id_sub.back(); return }
                colours.listIndex = currentIndex
                colours.stage = currentIndex - 1
            }
            Component.onCompleted: currentIndex = colours.listIndex
        }
    }

    Component {
        id: pickerComp
        Item {
            id: page
            width: 490
            height: 490
    property var palette: [
            "#ffffff", "#e0202a", "#e8215f", "#d81b8c", "#c026d3",
            "#8e3bea", "#5a4bf0", "#2f6bff", "#1f9bf0", "#58d7e6",
            "#1fc8a9", "#3ecf5a", "#a6d82a", "#f2b824", "#f27a1a"
        ]
        // outer rings: stock silver, white, graphite, then the hues
        property var palette2: [
            "#b4b7c0", "#ffffff", "#5a5d66", "#e0202a", "#d81b8c",
            "#c026d3", "#8e3bea", "#5a4bf0", "#2f6bff", "#1f9bf0",
            "#58d7e6", "#1fc8a9", "#3ecf5a", "#f2b824", "#f27a1a"
        ]
        // tach numeral band: off (black), graphite, silver, bronze, then the hues
        property var palette3: [
            "#000000", "#5a5d66", "#9a9da6", "#8c7a62", "#e0202a",
            "#d81b8c", "#8e3bea", "#5a4bf0", "#2f6bff", "#1f9bf0",
            "#58d7e6", "#1fc8a9", "#3ecf5a", "#f2b824", "#f27a1a"
        ]
        readonly property int stage: colours.stage    // 0 = inner, 1 = outer, 2 = band
        property var cur: [palette, palette2, palette3][stage]
        property int count: palette.length          // all palettes have 15 entries (strip gradient stops)
        property int pick1: 3
        property int pick2: 0
        property int pick3: 0
        property int pick: [pick1, pick2, pick3][stage]
        property real step: strip.height / count
    
        function move(d) {
            var n = Math.max(0, Math.min(count - 1, pick + d))
            if (n === pick)
                return
            if (stage === 0) { pick1 = n; idRoot.themeColor = palette[n] }
            else if (stage === 1) { pick2 = n; idRoot.themeColor2 = palette2[n] }
            else                  { pick3 = n; idRoot.themeColor3 = palette3[n] }
        }
        function enter() { colours.stage = -1 }     // OK: back to the Inner / Outer / Band list
    
        Keys.onUpPressed: { move(-1); leftDial.menuTouch() }     // menuTouch: menu idle timer (LeftDial.qml)
        Keys.onDownPressed: { move(1); leftDial.menuTouch() }
        Keys.onEnterPressed: enter()
        Keys.onReturnPressed: enter()   // desktop preview only
        Keys.onTabPressed: enter()      // long OK
    
        Component.onCompleted: {
            forceActiveFocus();
            for (var i = 0; i < count; i++) {
                if (Qt.colorEqual(idRoot.themeColor, palette[i]))
                    pick1 = i
                if (Qt.colorEqual(idRoot.themeColor2, palette2[i]))
                    pick2 = i
                if (Qt.colorEqual(idRoot.themeColor3, palette3[i]))
                    pick3 = i
            }
            markerAnim.enabled = true
        }
    
        Item {
            id: content
            width: parent.width
            height: parent.height
            opacity: 0
            transform: Translate { id: contentSlide; y: 26 }
    
            ParallelAnimation {
                running: true
                NumberAnimation { target: content; property: "opacity"; to: 1; duration: 300; easing.type: Easing.OutCubic }
                NumberAnimation { target: contentSlide; property: "y"; to: 0; duration: 340; easing.type: Easing.OutCubic }
            }
    
            Text {     // DialMenuList header: title + divider
                font.family: idRoot.fontMedium
                x: 111; y: 66; width: 268; height: 34
                color: "#8b8e96"
                text: [qsTr("Accent"), qsTr("Dial Rings"), qsTr("Rev Band")][page.stage]
                font.pixelSize: 24
                font.letterSpacing: 1.5
                fontSizeMode: Text.Fit
                minimumPixelSize: 18
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
            Rectangle { x: 185; y: 110; width: 120; height: 1; color: "#2b2d33" }
    
            Rectangle {
                id: strip
                x: 215
                y: 158
                width: 60
                height: 180
                radius: 14
                border.width: 1
                border.color: "#33ffffff"
                gradient: Gradient {
                    GradientStop { position: 0.0;       color: page.cur[0] }
                    GradientStop { position: 1 / 15;    color: page.cur[0] }
                    GradientStop { position: 1.02 / 15; color: page.cur[1] }
                    GradientStop { position: 1.5 / 15;  color: page.cur[1] }
                    GradientStop { position: 2.5 / 15;  color: page.cur[2] }
                    GradientStop { position: 3.5 / 15;  color: page.cur[3] }
                    GradientStop { position: 4.5 / 15;  color: page.cur[4] }
                    GradientStop { position: 5.5 / 15;  color: page.cur[5] }
                    GradientStop { position: 6.5 / 15;  color: page.cur[6] }
                    GradientStop { position: 7.5 / 15;  color: page.cur[7] }
                    GradientStop { position: 8.5 / 15;  color: page.cur[8] }
                    GradientStop { position: 9.5 / 15;  color: page.cur[9] }
                    GradientStop { position: 10.5 / 15; color: page.cur[10] }
                    GradientStop { position: 11.5 / 15; color: page.cur[11] }
                    GradientStop { position: 12.5 / 15; color: page.cur[12] }
                    GradientStop { position: 13.5 / 15; color: page.cur[13] }
                    GradientStop { position: 1.0;       color: page.cur[14] }
                }
            }
    
            Column {    // step label + 2-dot indicator, left of the strip
                x: 95
                width: 104
                anchors.verticalCenter: strip.verticalCenter
                spacing: 10
                Text {
                    font.family: idRoot.fontMedium
                    width: parent.width
                    color: "#ffffff"
                    opacity: 0.85
                    text: [qsTr("Accent"), qsTr("Dial Rings"), qsTr("Rev Band")][page.stage]
                    font.pixelSize: 20
                    fontSizeMode: Text.HorizontalFit
                    horizontalAlignment: Text.AlignRight
                }
                Row {
                    anchors.right: parent.right
                    spacing: 6
                    Repeater {
                        model: 3
                        Rectangle {
                            width: 6; height: 6; radius: 3
                            color: "#ffffff"
                            opacity: index === page.stage ? 1 : 0.3
                        }
                    }
                }
            }
    
            Item {
                id: marker
                x: strip.x - 10
                width: strip.width + 20
                height: 14
                y: strip.y + (page.pick + 0.5) * page.step - height / 2
                Behavior on y {
                    id: markerAnim
                    enabled: false      // no slide to the stored colour on entry
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
    
                Rectangle {     // notch around the strip
                    anchors.fill: parent
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: "#ffffff"
                }
    
                Rectangle {     // preview of the picked colour
                    x: parent.width + 14
                    width: 24
                    height: 24
                    radius: 12
                    anchors.verticalCenter: parent.verticalCenter
                    color: page.cur[page.pick]
                    border.width: 1
                    border.color: "#88ffffff"
                }
            }
    
            Text {      // Enter = back
                font.family: idRoot.fontRegular
                x: 95
                y: 356
                width: 300
                height: 34
                color: idRoot.themeColor
                text: qsTranslate("DialMainMenu", "Back")
                font.pixelSize: 26
                fontSizeMode: Text.Fit
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
        }
        }
    }
}
