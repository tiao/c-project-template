#include "calc.h"
#include <stdint.h>

int32_t calc_add(int32_t num_a, int32_t num_b)
{
    return num_a + num_b;
}

int32_t calc_sub(int32_t num_a, int32_t num_b)
{
    return num_a - num_b;
}

int32_t calc_mul(int32_t num_a, int32_t num_b)
{
    return num_a * num_b;
}

calc_err_t calc_div(int32_t num_a, int32_t num_b, int32_t *result)
{
    if (num_b == 0) {
        return CALC_ERR_DIV_BY_ZERO;
    }
    *result = num_a / num_b;
    return CALC_OK;
}
