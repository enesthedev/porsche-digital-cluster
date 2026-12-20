import QtQuick 2.0
import "../../js/qwcommon.js" as Qw

// Left outer gauge: engine oil temperature, 60..150 C with the red zone from 140; battery voltage underneath.
ArcGauge {
    cx: 198
    cy: 187
    side: -1
    value: idRoot.oilTemp
    from: 60
    to: 150
    redFrom: 140
    labels: [80, 140]          // numerals on two ticks only; every tick is still drawn
    showValue: false           // owner: no number, the needle and its glyph only; battery voltage right under the glyph
    subIcon: "../../oem/icons/battery.png"
    property int batVol: idRoot.v("bat_vol")    // tenths of a volt, 0 = no data
    subText: batVol > 0 ? (batVol / 10).toFixed(1) + " V" : ""
    redTo: 150
    valid: value > 0        // 0 = no data: "– –", empty arc, marker parked
    valueText: "" + Qw.temprature_unit_process(value)
    unitText: Qw.get_temprature_unit()
    icon: "../../oem/icons/oil_temp.png"
    iconRed: "../../oem/icons/oil_temp_red.png"
}
