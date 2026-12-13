#include <stdio.h>

int main(void)
{
    int n = 5, *m;		/* n is a regular int, m is a pointer to an int address */

    m = &n;

    printf("%d %p\n", n, m);
    printf("%p %d\n", &n, *m);

    printf("%d\n", *(&n));
    printf("%p\n", &(*m));	/* works */
/*printf("%p\n", &(5));        won't work because 5 is not stored in memory */

    return 0;
}
