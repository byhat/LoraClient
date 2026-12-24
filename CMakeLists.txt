cmake_minimum_required(VERSION 3.16)

project(LoraClient VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

option(BUILD_TESTS "BUILD UNIT TESTS" OFF)

find_package(Qt6 COMPONENTS Core Qml Gui Concurrent REQUIRED)

if(BUILD_TESTS)
    # GoogleTest
    include(FetchContent)
    FetchContent_Declare(
      googletest
      URL https://github.com/google/googletest/archive/refs/tags/v1.14.0.zip
    )
    FetchContent_MakeAvailable(googletest)
    enable_testing()
endif()

if(ANDROID)
    set(ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_SOURCE_DIR}/android")
    set(QT_ANDROID_TARGET_SDK_VERSION "34")
    # Explicitly set Android SDK versions to avoid Qt defaulting to 35
    set(CMAKE_ANDROID_API 34)
    set(CMAKE_ANDROID_BUILD_TOOLS_VERSION "34.0.0")
endif()

add_subdirectory(LoraClient)

if(BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

# documentation
file(GLOB DOC_FILES
    CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/doc/**/*.qmodel"
    # "${CMAKE_CURRENT_SOURCE_DIR}/doc/**/*.md"
    # "${CMAKE_CURRENT_SOURCE_DIR}/doc/**/*.drawio"
    # "${CMAKE_CURRENT_SOURCE_DIR}/doc/README*"
)

add_custom_target(doc_files SOURCES ${DOC_FILES})

# ---------------------------------------------------------------------------
# Packaging (CPack)
#
#   Windows: WiX .msi   - built with the system WiX 3 toolset (candle/light,
#                        CPACK_WIX_VERSION 3). Found on PATH or under the
#                        standard "WiX Toolset v3.x" install directories.
#                        No WiX on the machine? `cmake --install` still
#                        produces the complete self-contained install image.
#   Linux:   .deb + .tar.gz - dependencies computed by dpkg-shlibdeps.
# ---------------------------------------------------------------------------
if(NOT ANDROID)
    set(CPACK_PACKAGE_NAME "LoraClient")
    set(CPACK_PACKAGE_VENDOR "byhat")
    set(CPACK_PACKAGE_CONTACT "byhat <https://github.com/byhat>")
    set(CPACK_PACKAGE_DESCRIPTION_SUMMARY
        "Qt6 messenger for the Ebyte E22 LoRa module with optional WebRTC web streaming")
    set(CPACK_PACKAGE_DESCRIPTION_FILE "${CMAKE_CURRENT_SOURCE_DIR}/README.md")
    # the WiX generator picks the license dialog format by file extension,
    # and LICENSE has none - give it a .txt copy (converted to RTF internally)
    configure_file("${CMAKE_CURRENT_SOURCE_DIR}/LICENSE"
                   "${CMAKE_CURRENT_BINARY_DIR}/LICENSE.txt" COPYONLY)
    set(CPACK_RESOURCE_FILE_LICENSE "${CMAKE_CURRENT_BINARY_DIR}/LICENSE.txt")
    set(CPACK_PACKAGE_INSTALL_DIRECTORY "LoraClient")
    set(CPACK_PACKAGE_EXECUTABLES "LoraClient;LoRa Messenger")
    set(CPACK_PACKAGE_VERSION_MAJOR ${PROJECT_VERSION_MAJOR})
    set(CPACK_PACKAGE_VERSION_MINOR ${PROJECT_VERSION_MINOR})
    set(CPACK_PACKAGE_VERSION_PATCH ${PROJECT_VERSION_PATCH})
    set(CPACK_STRIP_FILES ON)
    # only what the app needs; the Unspecified component (crossserial
    # headers / static lib installed by the LoRaCore dependency chain)
    # stays out of the packages
    set(CPACK_COMPONENTS_ALL Runtime)
    # generators that pack monolithically ignore the component list, so also
    # prune the staged image directly before packing
    set(CPACK_PRE_BUILD_SCRIPTS
        "${CMAKE_CURRENT_SOURCE_DIR}/packaging/prune_staged_image.cmake")

    if(WIN32)
        set(CPACK_GENERATOR "WIX" CACHE STRING "CPack generators for Windows")
        set(CPACK_WIX_UPGRADE_GUID "6b3cd3f1-6fe0-4016-bd7e-102a07940b0c")
        set(CPACK_WIX_PRODUCT_ICON
            "${CMAKE_CURRENT_SOURCE_DIR}/LoraClient/resources/icons/icon.ico")
        set(CPACK_WIX_INSTALL_SCOPE "perMachine")
        # Use the system WiX 3 toolset (candle/light); the WiX 4+ `wix`
        # executable is not required.
        set(CPACK_WIX_VERSION 3)
        find_program(LORA_WIX_CANDLE candle)
        find_program(LORA_WIX_LIGHT light)
        if(NOT LORA_WIX_CANDLE OR NOT LORA_WIX_LIGHT)
            file(GLOB _lora_wix_bins
                "C:/Program Files (x86)/WiX Toolset v3.*/bin"
                "C:/Program Files/WiX Toolset v3.*/bin")
            foreach(_bin_dir IN LISTS _lora_wix_bins)
                if(NOT LORA_WIX_CANDLE AND EXISTS "${_bin_dir}/candle.exe")
                    set(LORA_WIX_CANDLE "${_bin_dir}/candle.exe")
                endif()
                if(NOT LORA_WIX_LIGHT AND EXISTS "${_bin_dir}/light.exe")
                    set(LORA_WIX_LIGHT "${_bin_dir}/light.exe")
                endif()
            endforeach()
        endif()
        if(LORA_WIX_CANDLE AND LORA_WIX_LIGHT)
            set(CPACK_WIX_CANDLE_EXECUTABLE "${LORA_WIX_CANDLE}")
            set(CPACK_WIX_LIGHT_EXECUTABLE "${LORA_WIX_LIGHT}")
        else()
            message(WARNING "CPack WIX: WiX 3 candle/light not found on this "
                            "machine - MSI packaging will fail")
        endif()
    elseif(UNIX AND NOT APPLE)
        set(CPACK_GENERATOR "DEB;TGZ" CACHE STRING "CPack generators for Linux")
        set(CPACK_DEBIAN_PACKAGE_MAINTAINER "byhat")
        set(CPACK_DEBIAN_PACKAGE_SECTION "comm")
        set(CPACK_DEBIAN_FILE_NAME "DEB-DEFAULT")
        set(CPACK_DEBIAN_PACKAGE_SHLIBDEPS ON)
        # GStreamer transports webrtcbin/nice/srtp as runtime-loaded plugins:
        # shlibdeps cannot see them, so require the plugin packages explicitly
        # (only when the app was actually built against GStreamer).
        if(TARGET QWebStream)
            get_target_property(_lora_qws_defs QWebStream COMPILE_DEFINITIONS)
            if(_lora_qws_defs MATCHES "WEBSTREAM_HAVE_GST")
                set(CPACK_DEBIAN_PACKAGE_DEPENDS
                    "gstreamer1.0-plugins-good, gstreamer1.0-plugins-bad, libnice10")
            endif()
        endif()
    endif()

    include(CPack)
endif()
