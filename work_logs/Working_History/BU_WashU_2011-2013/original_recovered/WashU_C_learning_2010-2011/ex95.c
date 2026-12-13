#include <stdio.h>
enum example { first, next, last };

int main(void)
{
    enum example a;

    for (a = first; a <= last; a++)
	if (!(a % 2))
	    printf("%d ", a);

    printf("\n");

    return 0;
}
