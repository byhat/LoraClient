import QtQuick
import QtQuick.Controls

// SpinBox with explicit colors; the up/down arrows are Canvas triangles -
// no font glyphs.
SpinBox {
    id: control

    property color backgroundColor: "#1e2035"
    property color borderColor: "#374151"
    property color focusedBorderColor: "#5a5fcf"
    property color textColor: "#e6e7ee"
    property color disabledTextColor: "#9ca3af"
    property color arrowColor: "#c5c6d0"
    property color arrowHoverColor: "#e6e7ee"
    property color arrowDisabledColor: "#4a4a66"
    property color arrowButtonColor: "#252540"

    implicitHeight: 36
    editable: true

    background: Rectangle {
        implicitWidth: 96
        implicitHeight: 36
        radius: 6
        color: control.backgroundColor
        border.width: 1
        border.color: control.activeFocus ? control.focusedBorderColor
                                           : control.borderColor
    }

    contentItem: TextInput {
        leftPadding: 6
        rightPadding: 34
        text: control.textFromValue(control.value, control.locale)
        font: control.font
        color: control.enabled ? control.textColor : control.disabledTextColor
        selectionColor: "#5a5fcf"
        selectedTextColor: "#e6e7ee"
        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter
        readOnly: !control.editable
        validator: control.validator
        inputMethodHints: Qt.ImhDigitsOnly
    }

    up.indicator: Rectangle {
        x: parent.width - width
        y: 0
        implicitWidth: 28
        implicitHeight: parent.height / 2
        radius: 6
        color: control.up.pressed ? "#2d2d44" : control.arrowButtonColor

        Canvas {
            anchors.centerIn: parent
            width: 10
            height: 6

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = control.enabled ?
                                    (control.up.pressed ? control.arrowHoverColor
                                                        : control.arrowColor)
                                    : control.arrowDisabledColor
                ctx.beginPath()
                ctx.moveTo(0, 6)
                ctx.lineTo(10, 6)
                ctx.lineTo(5, 0)
                ctx.closePath()
                ctx.fill()
            }
        }
    }

    down.indicator: Rectangle {
        x: parent.width - width
        y: parent.height / 2
        implicitWidth: 28
        implicitHeight: parent.height / 2
        radius: 6
        color: control.down.pressed ? "#2d2d44" : control.arrowButtonColor

        Canvas {
            anchors.centerIn: parent
            width: 10
            height: 6

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = control.enabled ?
                                    (control.down.pressed ? control.arrowHoverColor
                                                          : control.arrowColor)
                                    : control.arrowDisabledColor
                ctx.beginPath()
                ctx.moveTo(0, 0)
                ctx.lineTo(10, 0)
                ctx.lineTo(5, 6)
                ctx.closePath()
                ctx.fill()
            }
        }
    }
}
