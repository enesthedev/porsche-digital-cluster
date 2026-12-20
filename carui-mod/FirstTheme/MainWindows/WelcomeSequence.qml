import QtQuick 2.0

// Start-up welcome, played once when the layout appears after the splash (and at every ignition-on):
// bezels light up from the centre outward, every needle sweeps to full scale (1.2 s) and back (0.8 s), and the
// telltales run their lamp check (idRoot.bulbCheck) for 1.5 s. 2.3 s in total. Skipped when the car is moving.
// It only drives three idRoot properties: ringStage, needleSweep, bulbCheck.
Item {
    id: welcome
    visible: false
    function reset() { idRoot.ringStage = 3; idRoot.needleSweep = 0; idRoot.bulbCheck = false }
    Component.onCompleted: if (!(idRoot.v("speed") > 0)) seq.start()
    Component.onDestruction: reset()    // key-off in the middle of it must not leave the lamps lit
    SequentialAnimation {
        id: seq
        ScriptAction { script: { idRoot.ringStage = 0; idRoot.needleSweep = 0; idRoot.bulbCheck = true } }
        ParallelAnimation {
            SequentialAnimation {
                PauseAnimation { duration: 150 }
                ScriptAction { script: idRoot.ringStage = 1 }
                PauseAnimation { duration: 200 }
                ScriptAction { script: idRoot.ringStage = 2 }
                PauseAnimation { duration: 200 }
                ScriptAction { script: idRoot.ringStage = 3 }
            }
            SequentialAnimation {
                PauseAnimation { duration: 300 }
                NumberAnimation { target: idRoot; property: "needleSweep"; to: 1; duration: 1200; easing.type: Easing.InOutCubic }
                NumberAnimation { target: idRoot; property: "needleSweep"; to: 0; duration: 800; easing.type: Easing.InOutCubic }
            }
            SequentialAnimation {
                PauseAnimation { duration: 1500 }
                ScriptAction { script: idRoot.bulbCheck = false }
            }
        }
        ScriptAction { script: welcome.reset() }
    }
}
