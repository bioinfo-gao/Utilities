#include <stdio.h>

enum example { first, next = 4, last };

int main(void)
{
    printf(" %d %d %d\n", first, next, last);

    return 0;
}
