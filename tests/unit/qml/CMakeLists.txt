# Kova OS - QML component tests.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

find_package(Qt6 6.8 REQUIRED COMPONENTS QuickTest)

qt_add_executable(tst_shell_qml qml_tests.cpp)
target_link_libraries(tst_shell_qml PRIVATE
    kova_shelllib kova_shelllibplugin kova_uiplugin Qt6::QuickTest)
target_compile_definitions(tst_shell_qml PRIVATE KOVA_FIXTURES_DIR="${CMAKE_SOURCE_DIR}/tests/fixtures")

add_test(NAME tst_shell_qml COMMAND tst_shell_qml -input "${CMAKE_CURRENT_SOURCE_DIR}")
set_tests_properties(tst_shell_qml PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software")
