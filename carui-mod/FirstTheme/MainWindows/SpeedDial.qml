import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../../js/qwcommon.js" as Qw

Item {
    width: 650
    height: 608
    property int speed: 0
    property bool unit_km: true //qbridge.unit_km
    property bool new_view: false

    property var tableData: [
            {x: 0, y: 0},
            {x: 20, y: 27},
            {x: 40, y: 54},
            {x: 100, y: 128},
            {x: 180, y: 177},
            {x: 300, y: 256}
        ]


    function linearInterpolation(x) {
            // 1. 检查表格有效性
            if (tableData.length < 2) {
                console.error("表格数据不足，至少需要2个点！");
                return 0;
            }

            // 2. 处理边界情况：x 小于最小 x 值
            if (x <= tableData[0].x) {
                return tableData[0].y;
            }

            // 3. 处理边界情况：x 大于最大 x 值
            if (x >= tableData[tableData.length - 1].x) {
                return tableData[tableData.length - 1].y;
            }

            // 4. 查找 x 所在的区间（i 和 i+1）
            let i = 0;
            while (i < tableData.length - 1 && tableData[i + 1].x < x) {
                i++;
            }

            // 5. 线性插值公式：y = y_i + (y_{i+1} - y_i) * (x - x_i)/(x_{i+1} - x_i)
            const x0 = tableData[i].x;
            const y0 = tableData[i].y;
            const x1 = tableData[i + 1].x;
            const y1 = tableData[i + 1].y;
            const t = (x - x0) / (x1 - x0);
            return y0 + t * (y1 - y0);
        }



    function get_speed_bg()
    {
        if(new_view)
            return unit_km?"../../Images/FirstTheme/MainWindows/dail_speed_bg_small.png":"../../Images/FirstTheme/MainWindows/dail_speed_mil_bg_small.png"
        else
            return unit_km?"../../Images/FirstTheme/MainWindows/dail_speed_bg.png":"../../Images/FirstTheme/MainWindows/dail_speed_mil_bg.png"
    }

    Image {
        id: speed_bg
        anchors.fill: parent
        source: get_speed_bg()
        //source: "../../Images/FirstTheme/MainWindows/dail_speed_bg.png"
        fillMode: Image.PreserveAspectFit
        Image {
            id: speed_arrow
            x: 93
            y: 411
            width: 116
            height: 107
            source: "../../Images/FirstTheme/MainWindows/speed_arrow.png"
            fillMode: Image.Stretch
            transform: [
                // 旋转
                // Rotation提供了坐标轴和原点属性
                // 坐标轴有axis.x, axis.y, axis.z分别表示x轴， y轴， z轴
                // origin.x和origin.y指定原点
                // angle属性可用指定顺时针旋转的度数
                Rotation {
                    origin.x: 230
                    origin.y: -92
                    angle: linearInterpolation(speed)
                }
            ]
        }


        Text {
            id: text_unit_2
            x: 292
            y: 349
            width: 57
            height: 25
            color: idRoot.fontUnitColor
            //text: Qw.get_speed_unit()
            text:unit_km?"km/h":"mph"
            font.pixelSize: 24
            font.family: idRoot.fontMedium
            font.letterSpacing: 0.5
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }


    }



    Text {
        id: text_speed
        x: 224
        y: 247
        width: 189
        height: 96
        color: "#f4eeee"
        //text:  Qw.lenth_unit_process(speed).toFixed(0)
        text:unit_km?speed:(speed*mile_rate).toFixed(0)
        font.pixelSize: 122
        font.family: idRoot.fontLight
        font.letterSpacing: -2
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

}

/*##^##
Designer {
    D{i:0;formeditorColor:"#808080";formeditorZoom:1.1}
}
##^##*/
