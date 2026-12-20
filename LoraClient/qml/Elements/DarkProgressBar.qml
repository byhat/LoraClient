import QtQuick
import QtQuick.Controls

// ProgressBar with an explicit track and fill color (the palette-driven
// default track glows with the system theme).
ProgressBar {
    id: control

    property color trackColor: "#1e2035"
    property color trackBorderColor: "#374151"
    property color progressColor: "#4ade80"

    implicitWidth: 200
    implicitHeight: 8

    background: Rectangle {
        implicitWidth: 200
        implicitHeight: 8
        radius: 4
        color: control.trackColor
        border.width: 1
        border.color: control.trackBorderColor
    }

    contentItem: Item {
        clip: true

        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: 4
            color: control.progressColor
        }
    }
}
