import QtQuick 2.0

// Exterior-light telltales (layout 0): one straight row in the empty top band, left of the left turn arrow (centred
// 695,52, 38 high), on the arrow's centre line and ending ~55 px left of its ink. Order park, low, high, front fog, rear
// fog; all "info" role (28 high, width from the art); park (PDS sidelights) too, so every lamp has the same height.
// All four lamps share one lens and nothing sticks out above or below it. Screen coordinates: place at 0,0. ISO 2575: green in use,
// blue high beam, amber rear fog. High beam has no debounce, so a short headlight flash shows.
Item {
    Row {
        x: 615 - width       // right end ~55 px left of the left arrow's ink
        y: 52 - height / 2
        height: 28
        spacing: 22
        Telltale { role: "info"; icon: "park";      color: idRoot.isoGreen; active: !!idRoot.v("light_small") }
        Telltale { role: "info"; icon: "lowbeam";   color: idRoot.isoGreen; active: !!idRoot.v("light_dipped") }
        Telltale { role: "info"; icon: "highbeam";  color: idRoot.isoBlue;  delay: 0; active: !!idRoot.v("light_high") }
        Telltale { role: "info"; icon: "fog_front"; color: idRoot.isoGreen; active: !!idRoot.v("light_front_frog") }
        Telltale { role: "info"; icon: "fog_rear";  color: idRoot.isoAmber; active: !!idRoot.v("light_rear_frog") }
    }
}
