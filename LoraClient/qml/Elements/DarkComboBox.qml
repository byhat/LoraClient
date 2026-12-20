import QtQuick
import QtQuick.Controls

// ComboBox with explicit colors for the box, popup and delegates. The
// dropdown arrow is drawn as a Canvas triangle - no font glyphs.
ComboBox {
    id: control

    property color backgroundColor: "#1e2035"
    property color borderColor: "#374151"
    property color focusedBorderColor: "#5a5fcf"
    property color textColor: "#e6e7ee"
    property color disabledTextColor: "#9ca3af"
    property color arrowColor: "#c5c6d0"
    property color popupBackgroundColor: "#222236"
    property color popupBorderColor: "#2d2d44"
    property color delegateHoverColor: "#2a2a44"
    property color delegateHighlightColor: "#5a5fcf"
    property color delegateSelectedTextColor: "#e6e7ee"
    property color delegateTextColor: "#c5c6d0"

    implicitHeight: 36

    background: Rectangle {
        implicitWidth: 140
        implicitHeight: 36
        radius: 6
        color: control.backgroundColor
        border.width: 1
        border.color: control.activeFocus ? control.focusedBorderColor
                                           : control.borderColor
    }

    contentItem: Text {
        leftPadding: 10
        rightPadding: 34
        text: control.displayText
        font: control.font
        color: control.enabled ? control.textColor : control.disabledTextColor
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: Canvas {
        x: control.width - width - 10
        y: (control.height - height) / 2
        width: 12
        height: 8

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = control.arrowColor
            ctx.beginPath()
            ctx.moveTo(0, 0)
            ctx.lineTo(12, 0)
            ctx.lineTo(6, 8)
            ctx.closePath()
            ctx.fill()
        }
    }

    delegate: ItemDelegate {
        id: comboDelegate
        width: ListView.view.width
        highlighted: control.highlightedIndex === index

        background: Rectangle {
            radius: 4
            color: comboDelegate.highlighted ? control.delegateHighlightColor :
                   comboDelegate.hovered ? control.delegateHoverColor : "transparent"
        }

        contentItem: Text {
            leftPadding: 8
            rightPadding: 8
            text: comboDelegate.text
            font: control.font
            color: comboDelegate.highlighted ? control.delegateSelectedTextColor
                                             : control.delegateTextColor
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        hoverEnabled: true
    }

    popup: Popup {
        y: control.height + 2
        width: control.width
        padding: 4

        background: Rectangle {
            radius: 6
            color: control.popupBackgroundColor
            border.width: 1
            border.color: control.popupBorderColor
        }

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.delegateModel
            currentIndex: control.highlightedIndex

            ScrollBar.vertical: ScrollBar {
                implicitWidth: 6
                contentItem: Rectangle {
                    radius: 2
                    color: parent.pressed ? "#5a5fcf" : "#4a4a66"
                }
                background: Rectangle {
                    color: "transparent"
                }
            }
        }
    }
}
