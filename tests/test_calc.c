#include <stdarg.h>
#include <stddef.h>
#include <setjmp.h>
#include <cmocka.h>
#include "calc.h"

static void test_add_positive(void **state)
{
    (void)state;
    assert_int_equal(calc_add(2, 3), 5);
    assert_int_equal(calc_add(0, 0), 0);
    assert_int_equal(calc_add(-1, 1), 0);
}

static void test_add_overflow_boundary(void **state)
{
    (void)state;
    assert_int_equal(calc_add(INT32_MAX, 0), INT32_MAX);
}

static void test_sub(void **state)
{
    (void)state;
    assert_int_equal(calc_sub(10, 3), 7);
    assert_int_equal(calc_sub(0, 0), 0);
    assert_int_equal(calc_sub(-5, -3), -2);
}

static void test_mul(void **state)
{
    (void)state;
    assert_int_equal(calc_mul(3, 4), 12);
    assert_int_equal(calc_mul(0, 100), 0);
    assert_int_equal(calc_mul(-2, 3), -6);
}

static void test_div_ok(void **state)
{
    (void)state;
    int32_t result;
    assert_int_equal(calc_div(10, 2, &result), CALC_OK);
    assert_int_equal(result, 5);
}

static void test_div_truncates(void **state)
{
    (void)state;
    int32_t result;
    assert_int_equal(calc_div(7, 2, &result), CALC_OK);
    assert_int_equal(result, 3);
}

static void test_div_by_zero(void **state)
{
    (void)state;
    int32_t result;
    assert_int_equal(calc_div(10, 0, &result), CALC_ERR_DIV_BY_ZERO);
}

int main(void)
{
    const struct CMUnitTest tests[] = {
        cmocka_unit_test(test_add_positive),
        cmocka_unit_test(test_add_overflow_boundary),
        cmocka_unit_test(test_sub),
        cmocka_unit_test(test_mul),
        cmocka_unit_test(test_div_ok),
        cmocka_unit_test(test_div_truncates),
        cmocka_unit_test(test_div_by_zero),
    };
    return cmocka_run_group_tests(tests, NULL, NULL);
}
