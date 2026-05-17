cmake_minimum_required(VERSION 3.20)
project(c_project_template VERSION 0.1.0 LANGUAGES C)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

option(ENABLE_COVERAGE   "Enable code coverage instrumentation" OFF)
option(ENABLE_SANITIZERS "Enable AddressSanitizer and UBSan"    OFF)
option(ENABLE_VALGRIND   "Enable Valgrind memory check via CTest" OFF)

add_compile_options(-Wall -Wextra -Wpedantic -Werror)

if(ENABLE_SANITIZERS)
    add_compile_options(-fsanitize=address,undefined -fno-omit-frame-pointer)
    add_link_options(-fsanitize=address,undefined)
endif()

if(ENABLE_COVERAGE)
    include(cmake/CodeCoverage.cmake)
    append_coverage_compiler_flags()
endif()

add_subdirectory(lib)
add_subdirectory(src)

enable_testing()
add_subdirectory(tests)
