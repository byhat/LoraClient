import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Particles

import "../Elements"

Page {
    id: connectionPage

    background: Rectangle {
        color: "#22233a"
        border.color: "#2d2d44"
        border.width: 1

    }

    SnowBG {}

    ScrollView {
        anchors.fill: parent
        anchors.margins: 12

        clip: true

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

        ColumnLayout {
            width: parent.width
            spacing: 12

            Text {
                text: "Настройка подключения LoRa USB адаптера"
                font.bold: true
                font.pixelSize: 18
                color: "#e6e7ee"
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 12
            }

            RowLayout {
                spacing: 12
                Layout.fillWidth: true
                Layout.leftMargin: 14
                Layout.rightMargin: 14

                Label {
                    text: "Порт:"
                    font.pixelSize: 14
                    color: "#c5c6d0"
                }

                DarkComboBox {
                    id: portSelector
                    Layout.fillWidth: true
                    model: appEngine.availablePorts
                    currentIndex: 0
                }

                DarkButton {
                    text: "Обновить"
                    onClicked: appEngine.onGetInterfacesList()
                }
            }

            RowLayout {
                spacing: 12
                Layout.fillWidth: true
                Layout.leftMargin: 14
                Layout.rightMargin: 14

                Label {
                    text: "Скорость:"
                    font.pixelSize: 14
                    color: "#c5c6d0"
                }

                DarkComboBox {
                    id: baudSelector
                    Layout.fillWidth: true
                    model: ["1200", "2400", "4800", "9600", "19200", "38400", "57600", "115200"]
                    currentIndex: 3
                }
            }

            Text {
                text: "Статус: " + (appEngine.isConnected ? "Подключено" : "Отключено")
                color: appEngine.isConnected ? "#4ade80" : "#f87171"
                font.pixelSize: 14
                Layout.leftMargin: 14
                Layout.rightMargin: 14
            }

            Text {
                text: appEngine.lastError
                color: "#f87171"
                wrapMode: Text.Wrap
                visible: appEngine.lastError !== ""
                font.pixelSize: 13
                Layout.fillWidth: true
                Layout.leftMargin: 14
                Layout.rightMargin: 14
            }

            RowLayout {
                spacing: 12
                Layout.leftMargin: 14
                Layout.rightMargin: 14

                DarkButton {
                    text: "Подключиться"
                    onClicked: {
                        appEngine.portName = portSelector.currentText
                        appEngine.baudRate = parseInt(baudSelector.currentText)
                        appEngine.onOpenPort()
                    }
                    enabled: !appEngine.isConnected
                    normalColor: enabled ? "#4ade80" : "#374151"
                    hoveredColor: enabled ? "#5ee690" : "#374151"
                    pressedColor: enabled ? "#3cb86e" : "#374151"
                    textColor: enabled ? "#111827" : "#9ca3af"
                }

                DarkButton {
                    text: "Отключиться"
                    onClicked: appEngine.onClosePort()
                    enabled: appEngine.isConnected
                    normalColor: enabled ? "#f87171" : "#374151"
                    hoveredColor: enabled ? "#fb8a8a" : "#374151"
                    pressedColor: enabled ? "#d45b5b" : "#374151"
                    textColor: enabled ? "#111827" : "#9ca3af"
                }
            }

            // ---- Веб-стриминг интерфейса (QWebStreamDemo) ----
            // Скрывается целиком, когда стример недоступен: заглушка без
            // GStreamer (Android, GStreamer не найден) даёт state "unavailable".
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 14
                Layout.rightMargin: 14
                Layout.topMargin: 18
                Layout.bottomMargin: 6
                height: 1
                color: "#2d2d44"
                visible: appStream.available
            }

            Text {
                text: "Стриминг интерфейса (веб)"
                font.bold: true
                font.pixelSize: 16
                color: "#e6e7ee"
                Layout.leftMargin: 14
                Layout.rightMargin: 14
                visible: appStream.available
            }

            RowLayout {
                spacing: 12
                Layout.fillWidth: true
                Layout.leftMargin: 14
                Layout.rightMargin: 14
                visible: appStream.available

                DarkCheckBox {
                    id: streamEnableBox
                    text: "Трансляция"
                    checked: appStream.streamingEnabled
                    onToggled: appStream.streamingEnabled = checked
                }

                Item { Layout.fillWidth: true }

                Label {
                    text: "Порт:"
                    font.pixelSize: 14
                    color: "#c5c6d0"
                }

                DarkSpinBox {
                    id: streamPortBox
                    from: 1024
                    to: 65535
                    value: 8080
                    onValueModified: if (appStream.streamingEnabled)
                                         appStream.applyConfig(value, httpsBox.checked)
                }

                DarkCheckBox {
                    id: httpsBox
                    text: "HTTPS"
                    checked: true
                    onToggled: if (appStream.streamingEnabled)
                                   appStream.applyConfig(streamPortBox.value, checked)
                }
            }

            RowLayout {
                spacing: 8
                Layout.fillWidth: true
                Layout.leftMargin: 14
                Layout.rightMargin: 14
                visible: appStream.available

                Rectangle {
                    width: 10
                    height: 10
                    radius: 5
                    color: appStream.state === "streaming" ? "#4ade80" :
                           appStream.state === "waiting" || appStream.state === "negotiating" ? "#f5c518" :
                           appStream.state.indexOf("error") === 0 ? "#e05260" : "#888888"
                }

                Text {
                    text: {
                        if (appStream.state === "idle")
                            return "Выключено";
                        if (appStream.state === "waiting")
                            return "Ожидание подключения";
                        if (appStream.state === "negotiating")
                            return "Установка соединения";
                        if (appStream.state === "streaming")
                            return "Идёт трансляция";
                        return appStream.state;
                    }
                    color: appStream.state === "streaming" ? "#4ade80" :
                           appStream.state.indexOf("error") === 0 ? "#f87171" : "#c5c6d0"
                    font.pixelSize: 13
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: appStream.url + (appStream.url !== "" ? "  ·  " + appStream.fps + " fps  ·  " : "")
                          + (appStream.url !== "" ? (appStream.peerConnected ? "клиент подключён" : "нет клиентов") : "")
                    color: "#888888"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    Layout.maximumWidth: 420
                    visible: appStream.url !== ""
                }
            }

            // keep the port box in sync with the actual port the server
            // picked (it tries up to 16 consecutive ports)
            Connections {
                target: appStream
                function onUrlChanged() {
                    const m = appStream.url.match(/:(\d+)$/)
                    if (m)
                        streamPortBox.value = Number(m[1])
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }
}
