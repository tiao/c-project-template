#include "calc.h"
#include <stdint.h>
#include <stdio.h>

int main(void)
{
    int32_t result;

    printf("add(10, 3)  = %d\n", calc_add(10, 3));
    printf("sub(10, 3)  = %d\n", calc_sub(10, 3));
    printf("mul(10, 3)  = %d\n", calc_mul(10, 3));

    if (calc_div(10, 3, &result) == CALC_OK) {
        printf("div(10, 3)  = %d\n", result);
    }

    if (calc_div(10, 0, &result) == CALC_ERR_DIV_BY_ZERO) {
        printf("div(10, 0)  = division by zero\n");
    }

    return 0;
}
