# Kova OS - C++ unit tests for the shell services.
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Kova OS contributors

find_package(Qt6 6.8 REQUIRED COMPONENTS Test)

set(KOVA_CPP_TESTS
    desktopentry
    timeformatter
    appmodel
    iconlocator
    systeminfo
    imageproviders
)

foreach(test IN LISTS KOVA_CPP_TESTS)
    add_executable(tst_${test} tst_${test}.cpp)
    target_link_libraries(tst_${test} PRIVATE kova_shelllib Qt6::Test)
    target_compile_definitions(tst_${test} PRIVATE KOVA_FIXTURES_DIR="${CMAKE_SOURCE_DIR}/tests/fixtures")
    add_test(NAME tst_${test} COMMAND tst_${test})
    set_tests_properties(tst_${test} PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
endforeach()
