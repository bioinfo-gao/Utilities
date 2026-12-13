#include <stdio.h>

int main(void)
{
    int a[] = { 23, 18, 45, 98, 34, 981, -34, 17, 0 }, *m;
    char b[] = { 'm', 'a', 't', 'h', '\0' };	/* can be done this way, but = "math" is easier */

    m = &a[3];			/* points at 98 */

    printf("%d %d\n", a[3], *m);	/* prints out 98 98 */
    printf("%p %p\n", &a[3], m);

    m += 2;

    printf("%d %d\n", a[3], *m);	/* prints out 98 981 */
    printf("%p %p\n", &a[3], m);

    printf("%d\n", *m + 2);	/* by order of operations, done as (*m) + 2 = 983 */
    printf("%d\n", *(m + 2));	/* prints out 17 (981 -> -34 -> 17) */
    printf("%d\n", (*m) + 2);	/* prints out 983 (981 + 2 = 983) */

    return 0;
}
