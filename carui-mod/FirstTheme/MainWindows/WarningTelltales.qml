import QtQuick 2.0

// Footer telltale rows (replace the unplugged LED boards), sizes by role (Telltale): powertrain + doors under the
// left dial, chassis / restraints under the right dial. PARK sits in the gap at the tachometer's lower right and
// cruise beside its set speed in the tachometer (FirstMainItems, MidDial). Seat belts have no lamp here: the five per-seat figures (SeatBelts) are the belt display.
// Red = stop / act now, amber = have it checked. Low fuel also turns the fuel read-out amber.
Item {
    width: 1920
    height: 60

    Row {
        x: 466 - width / 2      // left dial centre
        height: parent.height
        spacing: 22
        // engine + battery also light with the engine off (key_status < 7): the vendor's lamp check, as on the real car
        Telltale { role: "critical"; icon: "engine";  color: idRoot.isoAmber; active: !!idRoot.v("engine_fault") || idRoot.v("key_status") < 7 }
        Telltale { role: "critical"; icon: "oil";     height: 28; color: (idRoot.v("engine_oil_low") === 2 || idRoot.v("key_status") < 7) ? idRoot.isoRed : idRoot.isoAmber; active: idRoot.v("engine_oil_low") > 0 || idRoot.v("key_status") < 7 }   // red with the engine off, like the real oil-pressure lamp
        Telltale { role: "critical"; icon: "coolant"; color: idRoot.isoRed;   active: !!idRoot.v("coolant_low_warning") }
        Telltale { role: "critical"; icon: "battery"; color: idRoot.isoRed;   active: !!idRoot.v("bat_fault") || idRoot.v("key_status") < 7 }
        Telltale { icon: "fuel";    color: idRoot.isoAmber; active: !!idRoot.v("fuel_low_warning") || idRoot.fuelStage > 0; delay: 1000 }
        Telltale { icon: "service"; color: idRoot.isoAmber; active: !!idRoot.v("oil_service"); delay: 1000 }
        // door / hood / tailgate open: the art follows what is open; red on the move, amber standing
        Telltale {
            icon: idRoot.v("door_hood") ? "hood" : (idRoot.v("rear_tail_box") ? "tailgate" : "door")
            color: idRoot.v("speed") > 5 ? idRoot.isoRed : idRoot.isoAmber
            active: idRoot.doorOpen || !!idRoot.v("rear_tail_box") || !!idRoot.v("door_hood")
        }
    }

    Row {
        x: 1477 - width / 2     // right dial centre
        height: parent.height
        spacing: 22
        Telltale { role: "critical"; icon: "brake"; color: idRoot.isoRed; active: !!idRoot.v("brake_system_warning") }
        Telltale { icon: "abs";      color: idRoot.isoAmber; active: !!idRoot.v("abs_warning") }
        Telltale { icon: "psm";      color: idRoot.isoAmber; active: !!idRoot.v("config_zz_off") }
        Telltale { icon: "steering"; color: idRoot.isoAmber; active: !!idRoot.v("eps_warning") }
        Telltale { role: "critical"; icon: "airbag"; color: idRoot.isoRed; active: !!idRoot.v("air_bag_warning") }
    }
}
