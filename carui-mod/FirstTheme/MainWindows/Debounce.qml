import QtQuick 2.0

// Boolean debounce: `out` follows `input` only after it has been stable for onDelay / offDelay ms,
// so a glitching MCU bit cannot make a telltale flicker or a chime stutter.
Item {
    id: deb
    visible: false
    property bool input: false
    property bool out: false
    property int onDelay: 300
    property int offDelay: 300
    onInputChanged: timer.restart()
    Timer { id: timer; interval: deb.input ? deb.onDelay : deb.offDelay; onTriggered: deb.out = deb.input }
}
