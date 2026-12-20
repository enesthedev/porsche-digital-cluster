import QtQuick 2.12

// Reusable left-dial menu: title + list + sliding gradient highlight + slide-up intro.
// Keys are handled here; pages react to onEntered(index). Long lists show 5 rows (60 px pitch) and scroll with the
// selection, keeping one row of context ahead; a chevron at the top / bottom edge and a dimmed edge row say the list
// continues that way (hidden at that end). Opacity-only animations, no Canvas.
// Row 0 is the back row (drawn dimmer); the cursor opens on row 1. Long OK (Key_Tab on the device) = back, unless the
// page sets longOkCustom and handles onLongOk itself. Any key restarts the menu idle timer (LeftDial.qml).
Item {
    id: root
    width: 490
    height: 490

    property string title: ""
    property var model: []                 // array of strings
    property alias currentIndex: listView.currentIndex
    property int rowHeight: 60
    property int listHeight: 300           // keep a multiple of rowHeight when the list scrolls (5 rows)
    property int fontSize: Math.min(28, Math.round(rowHeight * 0.70))
    property color accent: (typeof idRoot !== "undefined") ? idRoot.themeColor : "#58d7e6"   // fallback: standalone preview
    property int checkedIndex: -1          // row marked as "active" (dot after the label), -1 = none
    property var swatches: []              // optional colour per row ("" = none)
    // value rows: when `values` is set, labels go left and each row's value (StyledText) sits right-aligned
    property var values: []
    property var levels: []                // optional 0..100 per row: thin track under the row (sliders)
    property bool valueMode: true          // labels left-aligned, value column right (">" on rows that open a page)
    // edit mode (sliders, pickers): Up / Down emit adjust(+1 / -1) instead of moving; the page clears it on OK
    property bool editing: false
    signal adjust(int dir)
    // page mode (info pages: Warnings, Differential Locks, Software Version): the cursor stays on Back (row 0), no
    // highlight bar, only a thin accent marker beside Back; the other rows are read-only. Up / Down still adjust in edit mode.
    property bool pageMode: false

    // tuning knobs
    property int slideDistance: 26         // px rows travel up on entry
    property int introStagger: 40          // ms between rows
    property int highlightDuration: 240    // ms for the bar to reach the next row

    signal entered(int index)
    property bool longOkCustom: false
    signal longOk()
    function back() { listView.currentIndex = 0; root.entered(0) }

    // false while the page is animating in: highlight does not animate to the restored index
    property bool introDone: false
    Timer { interval: 350; running: true; onTriggered: root.introDone = true }

    // one handler for every key so the idle timer sees them all (pages may still add Keys.on<Key>Pressed)
    Keys.onPressed: {
        if (typeof leftDial !== "undefined") leftDial.menuTouch()
        if (event.key === Qt.Key_Up) editing ? root.adjust(1) : (pageMode ? 0 : listView.decrementCurrentIndex())
        else if (event.key === Qt.Key_Down) editing ? root.adjust(-1) : (pageMode ? 0 : listView.incrementCurrentIndex())
        else if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return) root.entered(listView.currentIndex)   // Return: desktop preview
        else if (event.key === Qt.Key_Tab) longOkCustom ? root.longOk() : root.back()
        else { event.accepted = false; return }
        event.accepted = true
    }
    // a new model array makes ListView jump to row 0 (Qt 5 and 6): put the cursor back on the row it was on.
    // _prev = the index before the last change; setModel's reset to 0 is the last change before modelChanged.
    property int _sel: 0
    property int _prev: 0
    Component.onCompleted: if (!pageMode && listView.currentIndex === 0 && listView.count > 1) listView.currentIndex = 1

    Item {
        id: header
        width: parent.width
        height: 129
        opacity: 0
        transform: Translate { id: headerSlide; y: 12 }

        Text {
            font.family: idRoot.fontMedium
            x: 111
            y: 66
            width: 268
            height: 34
            color: "#8b8e96"
            text: root.title
            font.pixelSize: 24
            font.letterSpacing: 1.5
            fontSizeMode: Text.Fit
            minimumPixelSize: 18
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
        }

        Rectangle { x: 185; y: 110; width: 120; height: 1; color: "#2b2d33" }   // 26 px above the list: room for the top chevron

        ParallelAnimation {
            running: true
            NumberAnimation { target: header; property: "opacity"; to: 1; duration: 280; easing.type: Easing.OutCubic }
            NumberAnimation { target: headerSlide; property: "y"; to: 0; duration: 320; easing.type: Easing.OutCubic }
        }
    }

    ListView {
        id: listView
        x: 75
        y: 136
        width: 340
        height: root.listHeight
        clip: true
        interactive: false
        model: root.model
        onCurrentIndexChanged: { root._prev = root._sel; root._sel = currentIndex }
        onModelChanged: if (root._prev > 0 && currentIndex === 0) currentIndex = Math.min(root._prev, count - 1)
        // scroll with the selection, one row of context kept ahead (the ends still stop at the first / last row)
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: root.rowHeight
        preferredHighlightEnd: root.listHeight - root.rowHeight
        highlightMoveVelocity: -1
        highlightMoveDuration: root.introDone ? root.highlightDuration : 0

        highlight: Item {
            opacity: root.introDone && !root.pageMode ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 260 } }

            Rectangle {     // soft body, fades out to both sides
                anchors.fill: parent
                anchors.topMargin: 3
                anchors.bottomMargin: 3
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0) }
                    GradientStop { position: 0.5; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, root.editing ? 0.26 : 0.14) }
                    GradientStop { position: 1.0; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0) }
                }
            }
            Repeater {      // hairlines top and bottom
                model: 2
                Rectangle {
                    width: parent.width
                    height: 1
                    y: index === 0 ? 3 : parent.height - 4
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0) }
                        GradientStop { position: 0.5; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.85) }
                        GradientStop { position: 1.0; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0) }
                    }
                }
            }
        }

        delegate: Item {
            id: row
            width: listView.width
            height: root.rowHeight
            property bool selected: ListView.isCurrentItem
            property string swatch: (root.swatches && root.swatches[index]) ? root.swatches[index] : ""
            property string value: (root.values && root.values[index] !== undefined) ? String(root.values[index]) : ""
            property var level: (root.levels && root.levels[index] !== undefined) ? root.levels[index] : -1
            property bool edit: selected && root.editing
            // first / last visible row while more rows lie beyond it: dimmed, so the list reads as continuing
            readonly property real vy: y - listView.contentY
            readonly property bool edge: !selected && ((vy < root.rowHeight / 2 && !listView.atYBeginning)
                                                      || (vy > root.listHeight - root.rowHeight * 1.5 && !listView.atYEnd))
            opacity: edge ? 0.35 : 1
            Behavior on opacity { NumberAnimation { duration: 180 } }

            Item {
                id: rowContent
                width: parent.width
                height: parent.height
                transform: Translate { id: rowSlide }

                Text {
                    font.family: idRoot.fontRegular
                    id: label
                    x: 20
                    width: root.valueMode ? parent.width - 40 - valueText.contentWidth - (row.swatch !== "" || index === root.checkedIndex ? 28 : 0) - 16
                                          : parent.width - 40
                    height: row.level >= 0 ? parent.height - 8 : parent.height
                    text: modelData
                    color: "#ffffff"
                    opacity: index === 0 ? (row.selected ? 0.75 : 0.35) : (row.selected ? 1 : 0.55)
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                    font.pixelSize: root.fontSize
                    fontSizeMode: Text.Fit
                    minimumPixelSize: 16
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: root.valueMode ? Text.AlignLeft : Text.AlignHCenter
                }

                Text {          // value, right-aligned
                    id: valueText
                    visible: root.valueMode
                    font.family: idRoot.fontRegular
                    anchors.right: parent.right
                    anchors.rightMargin: 20 + (row.swatch !== "" || index === root.checkedIndex ? 28 : 0)
                    height: label.height
                    verticalAlignment: Text.AlignVCenter
                    textFormat: Text.StyledText
                    text: row.value
                    color: row.edit ? root.accent : (row.selected || root.pageMode ? "#ffffff" : "#8b8e96")
                    font.pixelSize: root.fontSize - 4
                }

                Item {          // edit cue: small up / down chevrons left of the value
                    visible: row.edit && root.valueMode
                    width: 10; height: 22
                    x: valueText.x - 18
                    anchors.verticalCenter: valueText.verticalCenter
                    Repeater {
                        model: 4
                        Rectangle {
                            width: 6; height: 2; radius: 1; color: root.accent
                            x: index % 2 === 0 ? 0 : 4
                            y: index < 2 ? 3 : 17
                            rotation: (index % 2 === 0 ? -40 : 40) * (index < 2 ? 1 : -1)
                        }
                    }
                }

                Rectangle {     // page mode: thin accent marker left of Back
                    visible: root.pageMode && index === 0
                    x: 6; width: 3; height: 22; radius: 1
                    anchors.verticalCenter: label.verticalCenter
                    color: root.accent
                }

                Rectangle {     // slider track (levels), under the label
                    visible: row.level >= 0
                    x: 20
                    width: parent.width - 40
                    y: parent.height - 14
                    height: 2
                    radius: 1
                    color: "#2b2d33"
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(100, row.level)) / 100
                        height: parent.height
                        radius: 1
                        color: row.selected ? root.accent : "#8b8e96"
                        Behavior on width { NumberAnimation { duration: 120 } }
                    }
                }

                Rectangle {     // colour swatch, left of the label (right of the value in value mode)
                    visible: row.swatch !== ""
                    width: 16
                    height: 16
                    radius: 8
                    color: row.swatch !== "" ? row.swatch : "transparent"
                    border.width: 1
                    border.color: "#55ffffff"
                    x: root.valueMode ? parent.width - 20 - width : label.x + (label.width - label.contentWidth) / 2 - 16 - width
                    y: (label.height - height) / 2
                }

                Rectangle {     // "active" dot, right of the label
                    visible: index === root.checkedIndex
                    width: 8
                    height: 8
                    radius: 4
                    color: root.accent
                    x: root.valueMode ? parent.width - 24 - width : label.x + (label.width + label.contentWidth) / 2 + 16
                    y: (label.height - height) / 2
                }
            }

            SequentialAnimation {
                id: intro
                PauseAnimation { duration: 60 + Math.min(index, 8) * root.introStagger }
                ParallelAnimation {
                    NumberAnimation { target: rowContent; property: "opacity"; to: 1; duration: 300; easing.type: Easing.OutCubic }
                    NumberAnimation { target: rowSlide; property: "y"; to: 0; duration: 340; easing.type: Easing.OutCubic }
                }
            }

            Component.onCompleted: {
                if (!root.introDone) {
                    rowContent.opacity = 0
                    rowSlide.y = root.slideDistance
                    intro.start()
                }
            }
        }
    }

    // scroll cues: small chevrons in the menu colour, mirrored 6 px outside the list's top / bottom edge (the top one sits
    // midway between the title divider and the first row), shown only while rows lie that way
    Repeater {
        model: 2
        Item {
            readonly property bool down: index === 1
            x: listView.x + listView.width / 2 - 9
            y: down ? listView.y + listView.height + 6 : listView.y - 6 - height
            width: 18; height: 9
            opacity: root.introDone && (down ? !listView.atYEnd : !listView.atYBeginning) ? 0.6 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            Repeater {
                model: 2
                Rectangle {     // one stroke of the chevron, rotated about the apex
                    width: 11; height: 2; radius: 1
                    color: root.accent
                    x: index === 0 ? 0 : 7
                    y: 3.5
                    rotation: (index === 0 ? 35 : -35) * (parent.down ? 1 : -1)
                }
            }
        }
    }
}
