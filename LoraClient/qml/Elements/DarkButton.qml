import QtQuick
import QtQuick.Controls

// Button with every color set explicitly - it must look the same no matter
// which platform style / system theme Qt Quick Controls picks.
Button {
    id: control

    property color normalColor: "#3b4a8c"
    property color hoveredColor: "#4a5aa8"
    property color pressedColor: "#2d3a70"
    property color disabledColor: "#374151"
    property color textColor: "#e6e7ee"
    property color disabledTextColor: "#9ca3af"

    implicitHeight: 36

    background: Rectangle {
        radius: 4
        color: !control.enabled ? control.disabledColor :
               control.pressed ? control.pressedColor :
               control.hovered ? control.hoveredColor : control.normalColor
    }

    contentItem: Text {
        text: control.text
        font: control.font
        color: control.enabled ? control.textColor : control.disabledTextColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
