import QtQuick 2.0

// Air-suspension ride-height display for the chassis tips (DialTipIco, tip 3..6): five rungs, lowest at the bottom,
// the car's current level drawn as the long white rung; while the car is moving between levels, chevrons in the
// theme colour run in the travel direction on both sides. Same picture as the header's ride-height icon
// (image/chassis_level/0..4.png): level 0 = lowest (-2, loading) ... 2 = normal ... 4 = highest (+2, terrain).
Item {
    id: root
    width: 260
    height: 120

    property int level: -1   // qbridge.config_chassis_level, 0..4; anything else highlights no rung
    property int dir: 0      // +1 raising, -1 lowering, 0 at rest (no chevrons)
    property real phase: 0   // 0..3, position of the bright chevron along the travel direction

    NumberAnimation on phase {
        from: 0; to: 3; duration: 1100
        loops: Animation.Infinite
        running: root.dir !== 0 && root.visible
    }

    Repeater {
        model: 5
        Rectangle {
            readonly property int lvl: 4 - index           // top rung = highest level
            readonly property bool current: lvl === root.level
            width: current ? 145 : (lvl === 2 ? 107 : 83)  // normal level is the longer reference rung
            height: current ? 5 : 3
            radius: height / 2
            x: (root.width - width) / 2
            y: 8 + index * 26 - height / 2
            color: current ? "#ffffff" : "#3a3c42"
        }
    }

    Repeater {
        model: root.dir !== 0 ? 6 : 0   // 3 chevrons left, 3 right
        Item {
            readonly property int k: index % 3   // 0 = tail, 2 = head, in the travel direction
            readonly property real d: Math.abs(root.phase - k)
            x: index < 3 ? 18 : root.width - 18
            y: 60 - root.dir * (k - 1) * 17
            opacity: 0.2 + 0.8 * Math.max(0, 1 - Math.min(d, 3 - d) / 1.5)   // one bright chevron running tail -> head

            Repeater {
                model: 2   // the two arms, meeting at the apex
                Rectangle {
                    width: 20
                    height: 4
                    radius: 2
                    x: (index === 0 ? -6.5 : 6.5) - width / 2
                    y: -height / 2
                    rotation: (index === 0 ? -37.6 : 37.6) * root.dir
                    color: idRoot.themeColor
                    antialiasing: true
                }
            }
        }
    }
}
