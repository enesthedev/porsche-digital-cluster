import QtQuick 2.0
import "../../../qml/component"

Item {
    width: 490
    height: 490

    property int cur_pos:0
    property bool is_set: false
    rotation: 0
    id:id_MidBrightnessSetting


    Text {
        id: textTitle
           x: 87
           y: 72
           width: 268
           height: 44
           color: "#ffffff"
           text: qsTr("亮度设置")
           font.pixelSize: 35
           font.family: idRoot.fontMedium
           font.letterSpacing: 0.5
           verticalAlignment: Text.AlignVCenter
           horizontalAlignment: Text.AlignHCenter
       }


    BorderImage {
        id: borderImage
        x: 58
        y: 122
        width: 330
        height: 2
        source: "../image/title_line.png"
    }


    BorderImage {
        id: img_rec
        x: 60
        y: 132+cur_pos*50
        source: "../../../Images/FirstTheme/MainWindows/middle/rectangle.png"
        width: 330; height: 50
    }



    function get_text_color( pos )
    {
        if(cur_pos == pos && (is_set||cur_pos==0))
            return idRoot.themeColor;
        else
            return Qt.darker("#ffffff");

    }

    Text {
        id: text_0
        x: 179
        y: 138
        width: 84
        height: 36
        color: get_text_color(0)
        text: qsTr("返回")
        font.pixelSize: 25
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }



    Text {
        id: text_1
        x: 98
        y: 188
        width: 84
        height: 36
        color: get_text_color(1)
        text: qsTr("白天")
        font.pixelSize: 25
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    NormalProgressBar{
        id:day_bar
        x: 198
        y: 188
        width: 171
        height: 36
        percent:qbridge.config_brightness_day
        is_selected: cur_pos == 1 && is_set

    }



    Text {
        id: text_2
        x: 95
        y: 238
        width: 85
        height: 36
        color: get_text_color(2)
        text: qsTr("夜晚")
        font.pixelSize: 25
        font.family: idRoot.fontRegular
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    NormalProgressBar {
        id:nignt_bar
        x: 198
        y: 239
        width: 171
        height: 36
        percent: qbridge.config_brightness_night
        is_selected: cur_pos == 2 && is_set
    }




    Keys.onUpPressed: {
       if(is_set)
       {
           if(cur_pos == 1)
           {
                if(qbridge.config_brightness_day<100)
                    qbridge.config_brightness_day++;
           }
           else if(cur_pos == 2)
           {
               if(qbridge.config_brightness_night<100)
                   qbridge.config_brightness_night++;
           }
       }
       else
       {
           if(cur_pos>0)
               cur_pos--;

            qbridge.brightness_set_status= cur_pos;
       }
    }

    Keys.onDownPressed: {
        if(is_set)
        {
            if(cur_pos == 1)
            {
                 if(qbridge.config_brightness_day>2)
                     qbridge.config_brightness_day--;
            }
            else if(cur_pos == 2)
            {
                if(qbridge.config_brightness_night>2)
                    qbridge.config_brightness_night--;
            }
        }
        else
        {
           if(cur_pos<2)
               cur_pos++;

           qbridge.brightness_set_status= cur_pos;
        }
    }

    Keys.onEnterPressed: {
        if(cur_pos == 0)
        {
            id_dial_car_setting.show_menu = 1 //show menu
        }
        else
        {
            is_set = !is_set
        }
    }

    Component.onCompleted: {
        forceActiveFocus();
    }
}



/*##^##
Designer {
    D{i:0;formeditorColor:"#4c4e50"}
}
##^##*/
