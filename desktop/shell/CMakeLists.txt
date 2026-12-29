# Kova.Shell - the desktop shell.
#
# A static QML module with the shell's C++ services (system information,
# application discovery, settings) and the `kova-shell` executable that hosts
# it. The shell depends on the design system but never on applications.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

find_package(Qt6 6.8 REQUIRED COMPONENTS DBus Svg)

qt_add_library(kova_shelllib STATIC)

# QML singletons must be declared to the module's build system.
set_source_files_properties(ui/ShellState.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(kova_shelllib
    URI Kova.Shell
    VERSION 1.0
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/Kova/Shell"
    QML_FILES
        ui/ShellState.qml
        ui/Main.qml
        ui/Wallpaper.qml
        ui/TopBar.qml
        ui/DesktopClock.qml
        ui/DesktopIcons.qml
        ui/StartMenu.qml
        ui/Dock.qml
        ui/QuickSettings.qml
        ui/NotificationsPanel.qml
        ui/Personalise.qml
        ui/DesktopWidgets.qml
        ui/Scratchpad.qml
        ui/Toast.qml
    SOURCES
        src/desktopentry.h src/desktopentry.cpp
        src/appmodel.h src/appmodel.cpp
        src/iconlocator.h src/iconlocator.cpp
        src/systeminfo.h src/systeminfo.cpp
        src/timeformatter.h src/timeformatter.cpp
        src/wallpaperprovider.h src/wallpaperprovider.cpp
        src/notificationdaemon.h src/notificationdaemon.cpp
        src/systemdataprovider.h src/systemdataprovider.cpp
        src/networkclient.h src/networkclient.cpp
        src/bluetoothclient.h src/bluetoothclient.cpp
        src/mpriswatcher.h src/mpriswatcher.cpp
        src/shellsession.h src/shellsession.cpp
        src/shellsettings.h src/shellsettings.cpp
        src/shellsetup.h src/shellsetup.cpp
)

target_include_directories(kova_shelllib PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/src")
target_link_libraries(kova_shelllib PUBLIC kova_ui Qt6::DBus Qt6::Svg)

qt_add_executable(kova-shell
    src/main.cpp
)
target_compile_definitions(kova-shell PRIVATE
    KOVA_VERSION="${PROJECT_VERSION}"
    KOVA_FIXTURES_DIR="${CMAKE_SOURCE_DIR}/tests/fixtures")
# Link the backing library for the Qt dependencies and the plugin targets so
# CMake's finalization imports the static QML plugins into the executable.
target_link_libraries(kova-shell PRIVATE kova_shelllib kova_shelllibplugin kova_uiplugin)

install(TARGETS kova-shell RUNTIME DESTINATION bin)
