#include <stdio.h>

int main(void)
{
    int a[] = { 23, 18, 45, 98, 34, 981, 4, 17, 0 }, *m;

    m = a;			/* points to the beginning address of the array, a */

    printf("%d %d\n", a[0], *m);	/* print out 23 23 */
    printf("%p %p %p\n", a, &a[0], m);

    m = a + 4;
    printf("%d %d %d %d\n", a[4], *m, *(a + 4), *a + 4);	/* prints out 34 34 34 27 */

    printf("%d %d %d\n", *a + a[6], a[a[6]], *(m - a[6]));
    printf("%d %d %d\n", 23 + 4, a[4], *(m - 4));
    printf("%d %d %d\n", 27, 34, 23);

    return 0;
}
