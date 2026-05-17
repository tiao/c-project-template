find_package(cmocka REQUIRED)

add_executable(test_calc test_calc.c)
target_link_libraries(test_calc PRIVATE calc cmocka::cmocka)

add_test(NAME test_calc COMMAND test_calc)
set_tests_properties(test_calc PROPERTIES TIMEOUT 30)

if(ENABLE_VALGRIND)
    find_program(VALGRIND valgrind REQUIRED)
    add_test(
        NAME test_calc_valgrind
        COMMAND ${VALGRIND}
            --error-exitcode=1
            --leak-check=full
            --show-leak-kinds=all
            --track-origins=yes
            $<TARGET_FILE:test_calc>
    )
    set_tests_properties(test_calc_valgrind PROPERTIES TIMEOUT 120)
endif()

if(ENABLE_COVERAGE)
    setup_target_for_coverage_lcov(
        NAME coverage
        EXECUTABLE ctest --output-on-failure
        DEPENDENCIES test_calc
        EXCLUDE "*/tests/*"
    )
endif()
