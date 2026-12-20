import QtQuick 2.0
import "../../js/qwcommon.js" as Qw

// Right outer gauge: engine coolant temperature, 60..130 C with the red zone from 115 (the 955's fan runs ~100-105).
// Value from idRoot.coolant: engine off it is the oil temperature as an estimate, drawn dimmed. 0 = no data,
// shown as "– –" with an empty arc and the marker parked at the low end. Fuel lives under the tachometer (MidDial).
ArcGauge {
    cx: 180
    cy: 190
    side: 1
    value: idRoot.coolant
    estimated: idRoot.coolantEstimated
    from: 60
    to: 130
    redFrom: 115
    // The car sends the cluster a damped value (it jumps 80 <-> 90, nothing between), so like the OEM gauge the
    // 78..102 band is squeezed into a few degrees around the middle: normal running holds the needle still.
    // Above that the scale opens up again, so real overheating still climbs clearly into the red (115+).
    curve: [[60, 0], [78, 0.45], [102, 0.52], [115, 0.80], [130, 1]]
    ticks: [90, 120]
    labels: [90, 120]
    showValue: false           // owner: no number, the needle only
    redTo: 130
    valid: value > 0
    valueText: "" + Qw.temprature_unit_process(value)
    unitText: Qw.get_temprature_unit()
    icon: "../../oem/icons/coolant_temp.png"
    iconRed: "../../oem/icons/coolant_temp_red.png"
}
