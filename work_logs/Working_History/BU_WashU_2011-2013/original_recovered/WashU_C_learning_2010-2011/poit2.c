/* pointers2.c */

#include <stdio.h>

int main(void)
{
    char a[] = "pointers", *m;

    m = &a[3];			/* points at 'n' */

    printf("%c %c\n", a[3], *m);	/* prints out n n */
    printf("%p %p\n", &a[3], m);

    m += 2;

    printf("%c %c\n", a[3], *m);	/* prints out n e */
    printf("%p %p\n", &a[3], m);

    return 0;
}
