#include <stdio.h>
#include "calculate.h"

int main()
{
    float numbers[] = {1.0, 2.0, 3.0, 4.0, 5.0};
    int size = sizeof(numbers) / sizeof(numbers[0]);
    float average = avg(numbers, size);
    printf("Average: %.2f\n", average);
    return 0;
}
