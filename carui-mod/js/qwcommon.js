var Laytout = {
 layout1:  0,
 layout2 : 1,
 layout3_svr : 2,
 layout4_svw:  3,
 layout5_svb : 4,
 layout_link : 100,
};


var zlink_state_names= [
    qsTr("等待初始化"),
    qsTr("等待授权"),
    qsTr("等待设备"),
    qsTr("启动中"),
    qsTr("已启动"),
    qsTr("失败"),
    qsTr("结束"),
]

var tips_text= [
   qsTr(""),
   qsTr("后座儿童安全锁开启"),
   qsTr("后座儿童安全锁关闭"),

   qsTr("底盘下降中..."),
   qsTr("底盘已锁定为常规"),
   qsTr("底盘上升中..."),
   qsTr("底盘已锁定为最高"),

   qsTr("自动停止/启动\r\n已启用"),
   qsTr("自动停止/启动\r\n已关闭"),

   qsTr("ESP开启"),
   qsTr("ESP关闭"),


    qsTr("HDC开启"),
    qsTr("HDC关闭"),

    qsTr("限速器已取消"),
    qsTr("智能钥匙\r\n不在车辆中"),

    qsTr(""),//TipDoorOpen
    qsTr(""),//TipFractionMode
    qsTr(""),//TipTpmsWarning
    qsTr("胎压故障"),//TipTpmsFault

    qsTr("燃油液位低"),//TipFuelLow
    qsTr("巡航取消"),//TipCruiseOff
    qsTr("巡航超弛"),//TipCruiseOverride

    qsTr("清洗液液位低"), //TipWasherFluidLevelLow
    qsTr("刹车油油位低"), //TipBrakeFluidLevelWarning
    qsTr("刹车片磨损"),   //TipBrakePadWearLampReq


    qsTr("发动机故障"), //TipEngineFault
    qsTr("安全气囊故障"), //TipAirBagFault
    qsTr("EPS故障"),   //TipEpsFault
    qsTr("冷却液不足"),   //TipACoolant_low_warning
    qsTr("刹车系统故障"),   //TipBrakeSystemWarning

    qsTr("ABS故障"), //TipAbs_warning
    qsTr("充电故障"), //TipBat_warning
    qsTr("机油液位低"),   //TipEngine_oil_low
    qsTr("机油液位极低"),   //TipEngine_oil_crital_low
    qsTr("机油液位高"),   //TipEngine_oil_high
    qsTr("需要维护"),     //TipMaintance
    "",//TipTelPhone
    qsTr("加注柴油机尾气处理液"), //TipUreaMaintance
]

// index = tip id (same order as tips_text). Icon paths are relative to the QML that shows them (LeftDial/).
var tips_ico= [
    "",
    "../../../oem/icons/child_lock.png",
    "../../../oem/icons/child_unlock.png",
    "../../../oem/icons/chassis.png",   // chassis tips: small glyph for WarningItem; DialTipIco draws ChassisLevel.qml instead
    "../../../oem/icons/chassis.png",   // chassis tips: small glyph for WarningItem; DialTipIco draws ChassisLevel.qml instead
    "../../../oem/icons/chassis.png",   // chassis tips: small glyph for WarningItem; DialTipIco draws ChassisLevel.qml instead
    "../../../oem/icons/chassis.png",   // chassis tips: small glyph for WarningItem; DialTipIco draws ChassisLevel.qml instead
    "",
    "",
    "",
    "",
    "",
    "",
    "../../../oem/icons/warning_amber.png",
    "../../../oem/icons/key.png",
    "",
    "",
    "",
    "../../../oem/icons/tpms.png",
    "../../../oem/icons/fuel.png",
    "../../../oem/icons/cruise_standby.png",
    "../../../oem/icons/cruise_standby.png",
    "../../../oem/icons/washer.png",
    "../../../oem/icons/brake_sys.png",
    "../../../oem/icons/brake_pad.png",
    "../../../oem/icons/engine.png",
    "../../../oem/icons/airbag.png",
    "../../../oem/icons/steering.png",
    "../../../oem/icons/coolant.png",
    "../../../oem/icons/brake_sys.png",
    "../../../oem/icons/abs.png",
    "../../../oem/icons/battery.png",
    "../../../oem/icons/oil.png",
    "../../../oem/icons/oil_red.png",
    "../../../oem/icons/oil.png",
    "../../../oem/icons/service.png",
    "",
    "../../../oem/icons/warning_amber.png",
]

var gear_str= ["P", "R", "N", "D","S","M"]

var height_mode_icos=[
        "",
        "qrc:/Images/FirstTheme/MainWindows/icon/height_high.png",
        "qrc:/Images/FirstTheme/MainWindows/icon/height_entry.png",
        "qrc:/Images/FirstTheme/MainWindows/icon/height_lock.png",
        "",
        ""
        ]

 var belt_ico= ["",//"qrc:/Images/FirstTheme/MainWindows/bottom/ico_belt_gray.png",
                "qrc:/Images/FirstTheme/MainWindows/bottom/ico_belt_green.png",
                "qrc:/Images/FirstTheme/MainWindows/bottom/ico_belt_red.png"]


var traction_mode_ico= ["qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_0_yellow.png",
                         "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_1_yellow.png",
                         "",
                         "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_3_yellow.png",
                         "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_4_yellow.png",
                         "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_5_yellow.png",
                         "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_6_yellow.png",
                         "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_eco_yellow.png",]

var traction_mode_show_ico= ["",
                             "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_1_yellow.png",
                             "",
                             "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_3_yellow.png",
                             "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_4_yellow.png",
                             "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_5_yellow.png",
                             "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_6_yellow.png",
                             "qrc:/Images/FirstTheme/MainWindows/icon/fraction/fraction_eco_yellow.png",]

var oil_icos=["",
            "qrc:/Images/FirstTheme/MainWindows/icon/engine_oil_yellow.png",
            "qrc:/Images/FirstTheme/MainWindows/icon/engine_oil_red.png",
            "qrc:/Images/FirstTheme/MainWindows/icon/engine_oil_yellow.png"]



 var info_panel_list = [
    "./MidDate.qml",
    "./MidFuel.qml",
    "./MidTripShort.qml",
    "./MidTripLong.qml",
    "./MidAdas.qml",
    "./MidLogo.qml",
]


let  mile_rate = 0.621371


// t:-60 - 195
// angle:-55  0
function water_t_2_angle(t)
{
    if(t<50)
        t=50

    if(t>130)
        t=130

    var a=(-60.0)*(t-50)/(130-50)+30;

    return a
}



function get_temprature_unit()
{
    if(!qbridge.unit_temprature)
    {
        return "°C"
    }
    else
    {
        return "°F"
    }
}


function temprature_unit_process(a)
{
    if(!qbridge.unit_temprature)
    {
        return a
    }
    else
    {
        return (a*1.8+32.0).toFixed(0)
    }
}


function get_water_temperature_text()
{
   return  temprature_unit_process(qbridge.engin_temprature)+get_temprature_unit()
}

function get_water_temperature_ico()
{
   if(qbridge.engin_temprature<120)
       return  "qrc:/Images/FirstTheme/MainWindows/water_temp.png"
   else
       return  "qrc:/Images/FirstTheme/MainWindows/water_temp_red.png"
}




function get_e_oil_temperature_text()
{
   return  temprature_unit_process(qbridge.e_oil_temperature)+get_temprature_unit()
}


function get_e_oil_temperature_ico()
{
   if(qbridge.e_oil_temperature<120)
       return  "qrc:/FirstTheme/MainWindows/image/engin_oil_temp.png"
   else
       return  "qrc:/FirstTheme/MainWindows/image/engin_oil_temp_red.png"
}



function get_trip_short() {

    var v= qbridge.trip_auto;

    if(!qbridge.unit_km)
        v=v*mile_rate

    return v.toFixed(1)
}

function get_trip_a() {

    var v= qbridge.trip_a;

    if(!qbridge.unit_km)
        v=v*mile_rate

    return v.toFixed(1)
}

function get_time_short() {

    var v= qbridge.trip_time_auto;

    v=v/3600;

    return v.toFixed(1)
}

function get_time_a() {

    var v= qbridge.trip_time_a;

    v=v/3600;

    return v.toFixed(1)
}



function get_trip_name() {
    switch(qbridge.trip_sel)
    {
       case 0:
           return "A:";

       case 1:
           return "B:";

       default:
           return "AUTO:";
    }
}

function get_speed_unit() {
    if(qbridge.unit_km)
        return "km/h";
    else
        return "mph";
}


function limit_speed_value_process(v)
{
   if(v>0)
   {
       if(!qbridge.unit_km)
           v=v*mile_rate
       return v.toFixed(0)
   }
   else
        return "---"
}


function get_lenth_unit() {
    if(qbridge.unit_km)
        return "km"
    else
        return "mi"
}




function show_endurance_mileage()
{
    if(qbridge.endurance_mileage===0xffff)
        return "---"

    var v= qbridge.endurance_mileage/10.0

    if(!qbridge.unit_km)
        v=v*mile_rate

    return v.toFixed(0)
}

function show_avg_speed_short()
{
   let TRIP_MIN=0.2

   var v
   var bshow=false

  if(qbridge.trip_auto>TRIP_MIN)
  {
      v= qbridge.trip_speed_avg_auto
      bshow=true
  }

   if(bshow)
   {
       if(!qbridge.unit_km)
           v=v*mile_rate

       return v.toFixed(1)
   }
   else
        return "---"

}

function show_avg_speed_a()
{
   let TRIP_MIN=0.2

   var v
   var bshow=false

  if(qbridge.trip_a>TRIP_MIN)
  {
      v= qbridge.trip_speed_avg_a
      bshow=true
  }

   if(bshow)
   {
       if(!qbridge.unit_km)
           v=v*mile_rate

       return v.toFixed(1)
   }
   else
        return "---"

}

function show_avg_fuel_short()
{
    var vv= qbridge.fuel_consumption_trip_auto;

    if(vv<1.0)
        return "---";
    else
    {
        if(qbridge.unit_km)
            return vv.toFixed(1);
        else
            return (235.22/vv).toFixed(1)

    }
}


function show_avg_fuel_a()
{
    if(qbridge.trip_a<0.5)
        return "---"

    var vv= qbridge.fuel_consumption_trip_a;

    if(vv<1.0)
        return "---";
    else
    {
        if(qbridge.unit_km)
            return vv.toFixed(1);
        else
            return (235.22/vv).toFixed(1)

    }
}


function lenth_unit_process(a)
{
   if(qbridge.unit_km)
        return a
    else
        return a*mile_rate
}



function get_config_cruise_speed_str()
{
   if(qbridge.config_cruise_speed>0)
        return  lenth_unit_process(qbridge.config_cruise_speed).toFixed(0)+get_lenth_unit()
   else
        return "---"
}


function engine_fault_ico_visble()
{
    return qbridge.engine_fault||qbridge.key_status < 7
}


function bat_fault_ico_visble()
{
    return qbridge.bat_fault||qbridge.key_status < 7
}

function get_date_format_str()
{
    //if(qbridge.date_format === 0)
        return "dd.MM.yyyy"     // Turkish order, as the menu shows it
}

function get_gear_str()
{
    if(qbridge.gear === 3) //D
    {
        if(qbridge.manual_gear ===0)
        {
            return "D";
        }
        else
        {
            return "D"+qbridge.manual_gear;
        }
    }
    else if(qbridge.gear === 4) //S
    {
        if(qbridge.manual_gear ===0)
        {
            return "S";
        }
        else
        {
            return "S"+qbridge.manual_gear;
        }
    }
    else if(qbridge.gear === 5) //M
    {
        if(qbridge.manual_gear ===0)
        {
            return "M";
        }
        else
        {
            return "M"+qbridge.manual_gear;
        }
    }
    else
    {
        return Qw.gear_str[qbridge.gear]
    }

}

function is_sport_mode()
{
        return  qbridge.config_fraction_mode ===6
}

function get_mode_text(m)
{
    switch(m)
    {
    case 0:
        return "EFFICIENCY"

    case 1:
        return "COMFORT"

    case 2:
        return "AUTO"

    case 3:
        return "DYNAMIC"

    case 4:
        return "INDIVIDUAL"


    default:
        return "MODE "+m

    }
}

function get_mode_color(m)
{
    switch(m)
    {
    case 0:
        return "#00ff00"

    case 3:
        return "#ff0000"


    default:
        return "#f5f3f3"

    }
}


function get_difflock_img()
{

    switch(qbridge.config_diff_lock)
    {
    case 1:
        return "qrc:/FirstTheme/MainWindows/image/diff_lock/reducion_on.png"

    case 2:
        return "qrc:/FirstTheme/MainWindows/image/diff_lock/lock_1.png"

    case 3:
        return "qrc:/FirstTheme/MainWindows/image/diff_lock/lock2.png"


    default:
        return "qrc:/FirstTheme/MainWindows/image/diff_lock/reducion_off.png"

    }

}


var chassis_level_img= [
    "qrc:/FirstTheme/MainWindows/image/chassis_level/0.png",
    "qrc:/FirstTheme/MainWindows/image/chassis_level/1.png",
    "qrc:/FirstTheme/MainWindows/image/chassis_level/2.png",
    "qrc:/FirstTheme/MainWindows/image/chassis_level/3.png",
    "qrc:/FirstTheme/MainWindows/image/chassis_level/4.png",
   ]

function get_chassis_level_img()
{
    return chassis_level_img[qbridge.config_chassis_level]
}



