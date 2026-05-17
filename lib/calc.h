#pragma once

#include <stdint.h>

typedef enum {
    CALC_OK = 0,
    CALC_ERR_DIV_BY_ZERO,
} calc_err_t;

int32_t calc_add(int32_t num_a, int32_t num_b);
int32_t calc_sub(int32_t num_a, int32_t num_b);
int32_t calc_mul(int32_t num_a, int32_t num_b);
calc_err_t calc_div(int32_t num_a, int32_t num_b, int32_t *result);
