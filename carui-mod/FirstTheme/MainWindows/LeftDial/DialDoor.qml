import QtQuick 2.0

Item {
    width: 337
    height: 299
    rotation: 0
    scale: 1.5

    // Cayenne 955 top view. Every overlay is drawn on the same canvas as the
    // body (oem/gen_cayenne955.py), so they all share one geometry.
    Image {
        id: image_body
        x: 84
        y: 40
        width: 168
        height: 218
        source: "../../../oem/door/door_body.png"
    }

    Image {
        id: image_left_front
        anchors.fill: image_body
        source: "../../../oem/door/door_left_front.png"
        visible:qbridge.door_left_front
    }

    Image {
        id: image_left_rear
        anchors.fill: image_body
        source: "../../../oem/door/door_left_rear.png"
        visible:qbridge.door_left_rear
    }

    Image {
        id: image_right_front
        anchors.fill: image_body
        source: "../../../oem/door/door_right_front.png"
        visible:qbridge.door_right_front
    }

    Image {
        id: image_right_rear
        anchors.fill: image_body
        source: "../../../oem/door/door_right_rear.png"
        visible:qbridge.door_right_rear
    }

    Image {
        id: image_tail
        anchors.fill: image_body
        source: "../../../oem/door/door_tail.png"
        visible:qbridge.rear_tail_box
    }

    Image {
        id: image_hood
        anchors.fill: image_body
        source: "../../../oem/door/door_hood.png"
        visible:qbridge.door_hood
    }
}
