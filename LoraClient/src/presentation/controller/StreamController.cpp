#include "StreamController.hpp"

#include "WebStreamer.h"

#include <QtGlobal>

namespace {
// Self-signed demo pair shipped in the app resources; a fresh PEM pair can
// replace them without touching the code.
constexpr char kCertPath[] = ":/AppQml/resources/certs/cert.pem";
constexpr char kKeyPath[] = ":/AppQml/resources/certs/key.pem";
} // namespace

StreamController::StreamController(WebStreamer *streamer, QObject *parent)
    : QObject { parent }
    , m_streamer { streamer }
{
    if (m_streamer) {
        connect(m_streamer, &WebStreamer::streamingEnabledChanged,
                this, &StreamController::streamingEnabledChanged);
        connect(m_streamer, &WebStreamer::stateChanged,
                this, &StreamController::stateChanged);
        connect(m_streamer, &WebStreamer::urlChanged,
                this, &StreamController::urlChanged);
        connect(m_streamer, &WebStreamer::fpsChanged,
                this, &StreamController::fpsChanged);
        connect(m_streamer, &WebStreamer::peerConnectedChanged,
                this, &StreamController::peerConnectedChanged);
    }
}

bool StreamController::streamingEnabled() const
{
    return m_streamer ? m_streamer->streamingEnabled() : false;
}

bool StreamController::available() const
{
    return m_streamer && m_streamer->state() != QStringLiteral("unavailable");
}

QString StreamController::state() const
{
    return m_streamer ? m_streamer->state() : QString();
}

QString StreamController::url() const
{
    return m_streamer ? m_streamer->url() : QString();
}

int StreamController::fps() const
{
    return m_streamer ? m_streamer->fps() : 0;
}

bool StreamController::peerConnected() const
{
    return m_streamer ? m_streamer->peerConnected() : false;
}

void StreamController::applyConfig(int port, bool https)
{
    if (!m_streamer)
        return;
    m_port = port;
    m_https = https;
    m_streamer->shutdown();
    m_streamer->setTlsFiles(https ? QString::fromLatin1(kCertPath) : QString(),
                            https ? QString::fromLatin1(kKeyPath) : QString());
    m_streamer->start(static_cast<quint16>(port));
    emit streamingEnabledChanged();
}

void StreamController::setStreamingEnabled(bool on)
{
    if (!m_streamer)
        return;
    if (on)
        applyConfig(m_port, m_https);
    else
        m_streamer->shutdown();
}
