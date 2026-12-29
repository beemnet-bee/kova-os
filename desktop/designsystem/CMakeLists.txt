# Kova.Ui — the Kova design system as a QML module.
#
# Exposes the design tokens (Theme), the icon family and the reusable
# controls. Nothing in this module may depend on the shell, applications or
# system services: it is pure presentation.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

find_package(Qt6 6.8 REQUIRED COMPONENTS Svg)

qt_add_library(kova_ui STATIC)

# QML singletons must be declared to the module's build system.
set_source_files_properties(ui/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(kova_ui
    URI Kova.Ui
    VERSION 1.0
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/Kova/Ui"
    QML_FILES
        ui/Theme.qml
        ui/Icon.qml
        ui/GlassPanel.qml
        ui/KovaButton.qml
        ui/KovaSlider.qml
        ui/AppTile.qml
    SOURCES
        src/iconimageprovider.h
        src/iconimageprovider.cpp
        src/fonts.cpp
)

# Branding assets are embedded so the module is self-contained.
file(GLOB_RECURSE KOVA_ICON_FILES CONFIGURE_DEPENDS "${KOVA_BRANDING_DIR}/icons/kova/*.svg")
file(GLOB KOVA_APP_ICON_FILES CONFIGURE_DEPENDS "${KOVA_BRANDING_DIR}/icons/apps/*.svg")
file(GLOB KOVA_WALLPAPER_FILES CONFIGURE_DEPENDS "${KOVA_BRANDING_DIR}/wallpapers/*.svg")
file(GLOB KOVA_LOGO_FILES CONFIGURE_DEPENDS "${KOVA_BRANDING_DIR}/logo/*.svg")
file(GLOB KOVA_FONT_FILES CONFIGURE_DEPENDS "${KOVA_BRANDING_DIR}/fonts/Inter/*.ttf")
qt_add_resources(kova_ui "kova_branding"
    PREFIX "/kova"
    BASE "${KOVA_BRANDING_DIR}"
    FILES ${KOVA_ICON_FILES} ${KOVA_APP_ICON_FILES} ${KOVA_WALLPAPER_FILES} ${KOVA_LOGO_FILES}
           ${KOVA_FONT_FILES}
)

target_include_directories(kova_ui PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/src")
target_link_libraries(kova_ui PUBLIC Qt6::Quick Qt6::QuickControls2 Qt6::Svg)

set_target_properties(kova_ui PROPERTIES
    POSITION_INDEPENDENT_CODE ON
    AUTOMOC ON
)
