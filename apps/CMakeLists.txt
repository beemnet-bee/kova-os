# Kova applications: real, launchable programs sharing the Kova design
# system and the shell's services.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

# Shared bootstrap and helpers, as a QML module so the FileSystemHelper
# singleton is available to every application through Kova.Apps.Common.
qt_add_library(kova_appcommon STATIC)
qt_add_qml_module(kova_appcommon
    URI Kova.Apps.Common
    VERSION 1.0
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/Kova/Apps/Common"
    SOURCES
        common/appsetup.cpp
        common/appsetup.h
        common/filesystemhelper.cpp
        common/filesystemhelper.h
)
set_target_properties(kova_appcommon PROPERTIES POSITION_INDEPENDENT_CODE ON AUTOMOC ON)
target_include_directories(kova_appcommon PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/common")
target_link_libraries(kova_appcommon PUBLIC Qt6::Quick Qt6::QuickControls2 kova_shelllib)

set(KOVA_APPS
    settings
    files
    terminal
    systemmonitor
    store
    welcome
)

foreach(app IN LISTS KOVA_APPS)
    if(app STREQUAL "systemmonitor")
        set(APP_MODULE "SystemMonitor")
    else()
        string(SUBSTRING ${app} 0 1 APP_FIRST)
        string(SUBSTRING ${app} 1 -1 APP_REST)
        string(TOUPPER "${APP_FIRST}" APP_FIRST)
        set(APP_MODULE "${APP_FIRST}${APP_REST}")
    endif()
    qt_add_executable(kova-${app} ${app}/main.cpp)
    target_include_directories(kova-${app} PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/${app}")
    set(APP_EXTRA_SOURCES "")
    if(app STREQUAL "store")
        list(APPEND APP_EXTRA_SOURCES store/flatpakbackend.cpp store/flatpakbackend.h)
    endif()
    qt_add_qml_module(kova-${app}
        URI Kova.Apps.${APP_MODULE}
        VERSION 1.0
        OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/Kova/Apps/${APP_MODULE}"
        SOURCES ${APP_EXTRA_SOURCES}
        QML_FILES ${app}/ui/Main.qml
    )
    target_link_libraries(kova-${app} PRIVATE
        kova_appcommon kova_appcommonplugin kova_shelllib kova_shelllibplugin kova_uiplugin)
    install(TARGETS kova-${app} RUNTIME DESTINATION bin)
    install(FILES "${CMAKE_SOURCE_DIR}/apps/data/org.kovaos.${app}.desktop"
            DESTINATION share/applications)
endforeach()
