#pragma once

#include <QObject>
#include <QVariant>
#include <QByteArray>
#include <QString>

#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "src/core/usecases/SendUseCase.hpp"
#include "src/core/usecases/ReceiveUseCase.hpp"
#include "src/core/usecases/ConnectionUseCase.hpp"
#include "src/core/usecases/SaveImageUseCase.hpp"
#include <src/infrastructure/loggining/ILogger.hpp>

#include "src/domain/interfaces/IConnectionWorker.hpp"
#include "src/presentation/controller/QmlController.hpp"

class WebStreamer;
class StreamController;


class AppEngine : public QObject
{
    Q_OBJECT

public:
    explicit AppEngine(QObject *parent = nullptr);
    // out-of-line: unique_ptr members hold types that are only
    // forward-declared here
    ~AppEngine() override;
    void Init();

private:
    void setupQmlEngine();

    void setLogger();
    void setConnector();
    void setupConnections();
    void setupStreaming();

    void setupReceiveUcConnections();
    void setupConnectionUcConnections();
    void setupConnectionWConnections();
    void setupSaveImageUcConnections();
    void setupControllerUseCases();

    std::shared_ptr<IConnectionWorker> m_connector;
    std::unique_ptr<QmlController> m_controller;

    std::shared_ptr<SendUseCase> m_sendUseCase;
    std::unique_ptr<ReceiveUseCase> m_receiveUseCase;
    std::shared_ptr<ConnectionUseCase> m_connectionUseCase;
    std::shared_ptr<SaveImageUseCase> m_saveImageUseCase;
    infrastructure::ILoggerPtr m_logger;
    std::unique_ptr<QQmlApplicationEngine> m_engine;

    // Declared after m_engine so reverse destruction order tears the streamer
    // down while the captured QQuickWindow is still alive.
    std::unique_ptr<WebStreamer> m_webStreamer;
    std::unique_ptr<StreamController> m_streamController;

};
