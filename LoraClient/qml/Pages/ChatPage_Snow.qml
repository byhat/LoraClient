import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../Elements"

Page {
    id: chatPage

    background: Rectangle {
        color: "#22233a"
        border.color: "#2d2d44"
        border.width: 1

    }

    SnowBG {}

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        ListView {
            id: messageList
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8

            ScrollBar.vertical: ScrollBar {
                implicitWidth: 8
                contentItem: Rectangle {
                    radius: 2
                    color: parent.pressed ? "#5a5fcf" : parent.hovered ? "#4a4a66" : "#3a3a52"
                }
                background: Rectangle {
                    color: "transparent"
                }
            }

            onCountChanged: {
                if (count > 0) {
                    positionViewAtEnd()
                }
            }

            model: appEngine.messages
            delegate: ItemDelegate {
                width: ListView.view.width
                height: Math.max(40, contentItem.implicitHeight + 12)

                leftPadding: 12
                rightPadding: 12
                topPadding: 6
                bottomPadding: 6

                contentItem: Text {
                    id: messageText
                    width: parent.width - (parent.leftPadding + parent.rightPadding)
                    text: modelData.time + " [" + modelData.type + "] " + modelData.text
                    wrapMode: Text.Wrap
                    font.pixelSize: 14
                    color: modelData.type === "sent" ? "#a5baff" :
                           modelData.type === "received" ? "#a5e0aa" :
                           "#fca5a5"
                }

                background: Rectangle {
                    color: modelData.type === "sent" ? "#2a3b6e" :
                           modelData.type === "received" ? "#2a4a3a" :
                           "#4a2a3a"
                    border.color: "#333d66"
                    border.width: 1
                    radius: 8
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6
            visible: appEngine.sendProgress > 0 || appEngine.receiveProgress > 0

            ColumnLayout {
                visible: appEngine.sendProgress > 0
                spacing: 2

                RowLayout {
                    spacing: 8
                    Label {
                        text: "Отправка:"
                        font.bold: true
                        color: "#a5baff"
                    }
                    Label {
                        text: appEngine.sendProgressText
                        color: "#e6e7ee"
                    }
                    Label {
                        text: "(" + appEngine.sendProgress + "%)"
                        color: "#888"
                    }
                }

                DarkProgressBar {
                    Layout.fillWidth: true
                    value: appEngine.sendProgress / 100.0
                    progressColor: "#4ade80"
                }
            }

            ColumnLayout {
                visible: appEngine.receiveProgress > 0
                spacing: 2

                RowLayout {
                    spacing: 8
                    Label {
                        text: "Приём:"
                        font.bold: true
                        color: "#a5e0aa"
                    }
                    Label {
                        text: appEngine.receiveProgressText
                        color: "#e6e7ee"
                    }
                    Label {
                        text: "(" + appEngine.receiveProgress + "%)"
                        color: "#888"
                    }
                }

                DarkProgressBar {
                    Layout.fillWidth: true
                    value: appEngine.receiveProgress / 100.0
                    progressColor: "#60a5fa"
                }
            }
        }

        RowLayout {
            spacing: 10

            TextField {
                id: messageInput
                placeholderText: "Введите сообщение..."
                Layout.fillWidth: true
                onAccepted: sendButton.clicked()

                color: "#e6e7ee"
                placeholderTextColor: "#6b7280"

                background: Rectangle {
                    implicitWidth: 200
                    implicitHeight: 36
                    color: "#1e2035"
                    border.color: "#374151"
                    radius: 6
                }
            }

            DarkButton {
                id: sendButton
                text: "Отправить"
                onClicked: {
                    if (messageInput.text.trim() !== "") {
                        appEngine.onSendText(messageInput.text.trim())
                        messageInput.text = ""
                    }
                }

                normalColor: "#4ade80"
                hoveredColor: "#5ee690"
                pressedColor: "#3cb86e"
                textColor: "#0f172a"
            }
        }
    }
}
