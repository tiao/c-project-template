find_program(LCOV    lcov    REQUIRED)
find_program(GENHTML genhtml REQUIRED)

function(append_coverage_compiler_flags)
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} --coverage" PARENT_SCOPE)
    set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} --coverage" PARENT_SCOPE)
endfunction()

# setup_target_for_coverage_lcov(
#   NAME       <target>
#   EXECUTABLE <cmd> [args...]
#   DEPENDENCIES <targets...>
#   EXCLUDE    <glob>...       # patterns passed to lcov --remove
# )
function(setup_target_for_coverage_lcov)
    cmake_parse_arguments(ARG "" "NAME" "EXECUTABLE;DEPENDENCIES;EXCLUDE" ${ARGN})

    add_custom_target(${ARG_NAME}
        COMMAND ${LCOV} --directory . --zerocounters
        COMMAND ${ARG_EXECUTABLE}
        COMMAND ${LCOV} --directory . --capture --output-file coverage.info
        COMMAND ${LCOV} --remove coverage.info ${ARG_EXCLUDE} --output-file coverage.info --ignore-errors unused
        COMMAND ${GENHTML} coverage.info --output-directory coverage_html
        COMMAND ${CMAKE_COMMAND} -E echo "Coverage report: coverage_html/index.html"
        WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
        DEPENDS ${ARG_DEPENDENCIES}
        COMMENT "Generating lcov coverage report..."
    )
endfunction()
