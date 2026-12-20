#pragma once

#include <QObject>
#include <QString>

class WebStreamer;

// QML-facing bridge over WebStreamer. The streamer itself only exposes
// Q_PROPERTY reads plus a setStreamingEnabled() slot, while port/https
// changes go through its non-invokable start()/setTlsFiles() API - so the
// controller mirrors the QWebStreamDemo example's AppCore: applyConfig()
// rewrites the whole running configuration in one call.
class StreamController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool streamingEnabled READ streamingEnabled WRITE setStreamingEnabled NOTIFY streamingEnabledChanged)
    Q_PROPERTY(bool available READ available NOTIFY stateChanged)
    Q_PROPERTY(bool tlsAvailable READ tlsAvailable CONSTANT)
    Q_PROPERTY(QString state READ state NOTIFY stateChanged)
    Q_PROPERTY(QString url READ url NOTIFY urlChanged)
    Q_PROPERTY(int fps READ fps NOTIFY fpsChanged)
    Q_PROPERTY(bool peerConnected READ peerConnected NOTIFY peerConnectedChanged)

public:
    explicit StreamController(WebStreamer *streamer, QObject *parent = nullptr);

    bool streamingEnabled() const;
    bool available() const;
    bool tlsAvailable() const { return true; }
    QString state() const;
    QString url() const;
    int fps() const;
    bool peerConnected() const;

public slots:
    void setStreamingEnabled(bool on);
    void applyConfig(int port, bool https);

signals:
    void streamingEnabledChanged();
    void stateChanged();
    void urlChanged();
    void fpsChanged();
    void peerConnectedChanged();

private:
    WebStreamer *m_streamer = nullptr;
    int m_port = 8080;
    bool m_https = true;
};
