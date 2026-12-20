cmake_minimum_required(VERSION 3.16)

# options
unset(LET_IT_SNOW CACHE)
option(LET_IT_SNOW "Shows snow effect" OFF)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC OFF)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# find libs
find_package(Qt6 COMPONENTS Core Qml Quick Gui Concurrent QuickControls2 REQUIRED)
# spdlog dependency via FetchContent
include(FetchContent)
FetchContent_Declare(
    spdlog
    GIT_REPOSITORY https://github.com/gabime/spdlog.git
    GIT_TAG v1.14.1
)
FetchContent_MakeAvailable(spdlog)
find_package(Qt6 REQUIRED COMPONENTS Core)

# lora lib
add_subdirectory(src/infrastructure/gateway/LoRaCore)

# web streaming of the UI to browsers (QWebStreamDemo submodule).
# Self-contained: when GStreamer is not found - and it is never probed on
# Android - the module builds a no-op stub reporting state "unavailable",
# so the app links and runs unchanged on every platform.
add_subdirectory(src/infrastructure/streaming/QWebStreamDemo/src)

# add code files
qt_add_executable(${PROJECT_NAME}
    main.cpp

    # app
    src/application/AppEngine.hpp
    src/application/AppEngine.cpp
    
    # business-logic
    src/core/entities/MsgStructures.hpp
    src/core/entities/ConnectionSettings.hpp

    src/core/usecases/ConnectionUseCase.cpp
    src/core/usecases/ConnectionUseCase.hpp
    src/infrastructure/loggining/SpdlogLogger.cpp
    src/infrastructure/loggining/ILogger.hpp

    src/core/usecases/ReceiveUseCase.cpp
    src/core/usecases/ReceiveUseCase.hpp

    src/core/usecases/SendUseCase.cpp
    src/core/usecases/SendUseCase.hpp

    src/core/usecases/SaveImageUseCase.cpp
    src/core/usecases/SaveImageUseCase.hpp

    # lora
    src/domain/interfaces/IConnectionWorker.hpp
    src/domain/interfaces/IReceiveListener.hpp
    src/domain/interfaces/ISendListener.hpp
    src/domain/interfaces/IConnectionListener.hpp
    src/domain/interfaces/ISaveImageListener.hpp
    src/infrastructure/gateway/LoraWrapper.hpp

    # presentation
    src/presentation/models/UiStructures.hpp

    src/presentation/controller/QmlController.hpp
    src/presentation/controller/QmlController.cpp
    src/presentation/controller/StreamController.hpp
    src/presentation/controller/StreamController.cpp
    
    resources/icons/icon.ico
    resources/icons/app.rc
)

# check snow option
if(LET_IT_SNOW)
    # snow image
    set(SNOW_RESOURCE_FILE       resources/images/snowflake.png)

    # elements
    set(SNOW_QML_FILE            qml/Elements/SnowBG.qml)

    # pages
    set(CONNECTION_PAGE_QML_FILE qml/Pages/ConnectionPage_Snow.qml)
    set(CHAT_PAGE_QML_FILE       qml/Pages/ChatPage_Snow.qml)

    # main page
    set(MAIN_QML_FILE qml/Main_Snow.qml)

    # add macro for c++
    add_compile_definitions(LET_IT_SNOW)
else()
    set(CONNECTION_PAGE_QML_FILE qml/Pages/ConnectionPage.qml)
    set(CHAT_PAGE_QML_FILE       qml/Pages/ChatPage.qml)

    # main page
    set(MAIN_QML_FILE qml/Main.qml)
endif()

# link libs
target_link_libraries(${PROJECT_NAME} PRIVATE Qt6::Core spdlog::spdlog)

qt_add_qml_module(
    ${PROJECT_NAME}
    URI AppQml
    VERSION 1.0

    QML_FILES
        ${SNOW_QML_FILE}
        ${CHAT_PAGE_QML_FILE}
        ${CONNECTION_PAGE_QML_FILE}
        ${MAIN_QML_FILE}

        # dark themed controls with fully explicit colors, shared by all
        # page variants
        qml/Elements/DarkButton.qml
        qml/Elements/DarkCheckBox.qml
        qml/Elements/DarkComboBox.qml
        qml/Elements/DarkSpinBox.qml
        qml/Elements/DarkProgressBar.qml

    RESOURCES
        resources/icons/chat.svg
        resources/icons/setting.svg
        # self-signed pair for the HTTPS streaming player page
        resources/certs/cert.pem
        resources/certs/key.pem
        ${SNOW_RESOURCE_FILE}
)

set_target_properties(${PROJECT_NAME} PROPERTIES
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(${PROJECT_NAME}
PRIVATE
    Qt6::Core
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Gui
    Qt6::Concurrent
    LoRaCore::LoRaCore
    WebStream::QWebStream
    spdlog::spdlog
)

if(ANDROID)
    set(ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../android")
    
    # Add Android files to the executable
    target_sources(${PROJECT_NAME} PRIVATE
        # Android manifest
        ${ANDROID_PACKAGE_SOURCE_DIR}/AndroidManifest.xml
        
        # Gradle files
        ${ANDROID_PACKAGE_SOURCE_DIR}/build.gradle
        ${ANDROID_PACKAGE_SOURCE_DIR}/gradle.properties
        
        # Android resources - values
        ${ANDROID_PACKAGE_SOURCE_DIR}/res/values/libs.xml
        ${ANDROID_PACKAGE_SOURCE_DIR}/res/values/splashscreentheme.xml
        ${ANDROID_PACKAGE_SOURCE_DIR}/res/values/strings.xml
        
        # Android resources - xml
        ${ANDROID_PACKAGE_SOURCE_DIR}/res/xml/device_filter.xml
        ${ANDROID_PACKAGE_SOURCE_DIR}/res/xml/qtprovider_paths.xml

        # Serial on Android is provided by CrossSerial's embedded dex inside
        # libcrossserial (see its docs/android.md) - no app-level Java sources.
    )
    
    set_target_properties(${PROJECT_NAME} PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${ANDROID_PACKAGE_SOURCE_DIR}"
        ANDROID_GUI TRUE
        QT_ANDROID_DEPLOYQT_OPTIONS "--verbose"
    )
    
    # Qt6 Android-specific policies (QTP0002 NEW = automatic finalization,
    # hence no explicit qt_finalize_executable call here)
    qt_policy(SET QTP0001 NEW)
    qt_policy(SET QTP0002 NEW)
endif()

include(GNUInstallDirs)
install(TARGETS ${PROJECT_NAME}
    COMPONENT Runtime
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

if(WIN32 AND NOT ANDROID)
    # Copies the Qt runtime + QML modules (and MinGW runtime DLLs) next to
    # the executable at install time, so the CPack install image that ends
    # up inside the WiX .msi is self-contained.
    qt_generate_deploy_qml_app_script(
        TARGET ${PROJECT_NAME}
        OUTPUT_SCRIPT deploy_qml_script
        NO_UNSUPPORTED_PLATFORM_ERROR
    )
    install(SCRIPT ${deploy_qml_script} COMPONENT Runtime)

    # A GStreamer-linked build must ship the runtime too, otherwise the
    # installers won't start on machines without a system GStreamer. The
    # runtime root is located the same way the module located the libraries:
    # the linked import library first, then the GSTREAMER_1_0_ROOT_* env
    # hints, then the default C:/gstreamer/1.0/ layout.
    if(TARGET QWebStream)
        get_target_property(_lora_qws_defs QWebStream COMPILE_DEFINITIONS)
        if(_lora_qws_defs MATCHES "WEBSTREAM_HAVE_GST")
            set(_lora_gst_lib "${_webstream_lib_gstreamer-1.0}")
            set(_lora_gst_root "")
            if(_lora_gst_lib)
                # <root>/lib/libgstreamer-1.0.dll.a -> <root>
                get_filename_component(_lora_gst_root "${_lora_gst_lib}" DIRECTORY)
                get_filename_component(_lora_gst_root "${_lora_gst_root}" DIRECTORY)
            else()
                set(_lora_gst_hints "")
                foreach(_env_hint GSTREAMER_1_0_ROOT_MINGW_X86_64 GSTREAMER_1_0_ROOT_MSVC_X86_64)
                    if(DEFINED ENV{${_env_hint}})
                        list(APPEND _lora_gst_hints "$ENV{${_env_hint}}")
                    endif()
                endforeach()
                file(GLOB _lora_gst_defaults "C:/gstreamer/1.0/*")
                list(APPEND _lora_gst_hints ${_lora_gst_defaults})
                foreach(_hint IN LISTS _lora_gst_hints)
                    if(EXISTS "${_hint}/bin/libgstreamer-1.0-0.dll"
                            OR EXISTS "${_hint}/bin/gstreamer-1.0.dll")
                        set(_lora_gst_root "${_hint}")
                        break()
                    endif()
                endforeach()
            endif()
            if(NOT _lora_gst_root)
                message(WARNING "webstream: GStreamer-linked build, but the runtime "
                               "root was not located - installers will require "
                               "GStreamer installed on the target machine")
            else()
                set(LORA_GST_ROOT "${_lora_gst_root}")
                set(LORA_BUNDLE_EXE "${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}.exe")
                set(LORA_BINDIR "${CMAKE_INSTALL_BINDIR}")
                set(LORA_LIBDIR "${CMAKE_INSTALL_LIBDIR}")
                configure_file(${CMAKE_SOURCE_DIR}/packaging/bundle_gstreamer.cmake.in
                               ${CMAKE_CURRENT_BINARY_DIR}/bundle_gstreamer.cmake @ONLY)
                # COMPONENT Runtime: component-aware generators (WIX) stage
                # per component, and CPACK_COMPONENTS_ALL lists only Runtime -
                # a component-less script would be silently dropped.
                install(SCRIPT ${CMAKE_CURRENT_BINARY_DIR}/bundle_gstreamer.cmake
                        COMPONENT Runtime)
                message(STATUS "webstream: installers bundle the GStreamer runtime from ${_lora_gst_root}")
            endif()
        endif()
    endif()
endif()
