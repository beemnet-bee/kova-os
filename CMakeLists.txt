# Kova OS — top-level build.
#
# The source tree is organised by responsibility; each area documents its
# interface in docs/ARCHITECTURE.md. Only areas with something to build are
# added below; the remaining directories hold design notes until their phase.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

cmake_minimum_required(VERSION 3.21)

project(KovaOS
    VERSION 0.2.0
    DESCRIPTION "Kova OS: a desktop operating system built on Fedora Linux"
    LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(KOVA_BUILD_TESTS "Build the Kova OS test suite" ON)

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# Branding assets (logos, icons, wallpapers) are consumed by the desktop build.
set(KOVA_BRANDING_DIR "${CMAKE_SOURCE_DIR}/branding")

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Quick QuickControls2 Qml)
# Qt 6's GUI package depends on OpenGL. Finding it here, at the top level,
# keeps the imported OpenGL targets visible to Qt's deferred finalization
# steps, which run in subdirectory scopes.
set(OpenGL_GL_PREFERENCE GLVND)
find_package(OpenGL REQUIRED)
qt_standard_project_setup(REQUIRES 6.8)

if(KOVA_BUILD_TESTS)
    enable_testing()
endif()

add_subdirectory(desktop)
add_subdirectory(apps)

if(KOVA_BUILD_TESTS)
    add_subdirectory(tests)
endif()

message(STATUS "Kova OS ${PROJECT_VERSION}: Qt ${Qt6_VERSION}, tests ${KOVA_BUILD_TESTS}")
