import QtQuick
import QtQuick.Controls

// CheckBox with explicit colors and a geometric checkmark (two rotated
// bars) - no font glyphs, which are missing on some platforms.
CheckBox {
    id: control

    property color textColor: "#e6e7ee"
    property color boxBackgroundColor: "#1e2035"
    property color boxBorderColor: "#374151"
    property color checkedColor: "#5a5fcf"
    property color checkColor: "#e6e7ee"
    property color hoveredBorderColor: "#4a5aa8"

    spacing: 8
    implicitHeight: 20

    indicator: Rectangle {
        id: box
        implicitWidth: 20
        implicitHeight: 20
        x: control.leftPadding
        y: parent.height / 2 - height / 2
        radius: 4
        color: control.checked ? control.checkedColor : control.boxBackgroundColor
        border.width: 1
        border.color: control.checked ? control.checkedColor :
                      control.hovered ? control.hoveredBorderColor : control.boxBorderColor

        // checkmark: two rotated rounded bars, A(2,11) B(7,16) C(16,4)
        Rectangle {
            visible: control.checked
            x: 3.2
            y: 9.97
            width: 2.6
            height: 7.07
            radius: 1.3
            color: control.checkColor
            rotation: -45
        }
        Rectangle {
            visible: control.checked
            x: 10.2
            y: 2.5
            width: 2.6
            height: 15
            radius: 1.3
            color: control.checkColor
            rotation: 36.87
        }
    }

    contentItem: Text {
        text: control.text
        font: control.font
        color: control.enabled ? control.textColor : "#9ca3af"
        opacity: control.enabled ? 1.0 : 0.6
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        leftPadding: control.indicator.width + control.spacing
        elide: Text.ElideRight
    }
}
