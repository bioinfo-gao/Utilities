#include <stdio.h>

int main(void)
{
    int *n, m = 2, a[4] = { 3, 5, 9, 7 };	/*   *n is now a pointer to an int 
						   n will contain another int's 
						   address                         */

    n = &m;			/*   put the address of m into n     */

    printf("value at n's address=%d, m=%d\n", *n, m);	/* 2 2 */
    printf("n=%p, value of m's address=%p\n", n, &m);	/* memory address of m */
    printf("address of n=%p\n\n", &n);

    printf("base address of a[]=%p\n", a);
    printf("value of a+0=%p\n", a + 0);
    printf("value of a+1=%p\n\n", a + 1);	/* adds 4 to output, equal to one int */

    printf("address of a[0]=%p\n", &a[0]);
    printf("address of a[1]=%p\n\n", &a[1]);	/* adds 4 to output, equal to one int */

    printf("value of a[0]+1=%d\n", a[0] + 1);	/* prints out (no pointers) 3+1 = 4 */
    printf("value of a[1]+1=%d\n\n", a[1] + 1);	/* prints out (no pointers) 5+1 = 6 */

    printf("value of *(a+1) + 2 =%d\n", *(a + 1) + 2);	/* prints a[1]=5, so 5+2 = 7 */
    printf("value of *(a+1) + 2 =%d\n\n", *(a + 2) + 1);	/* prints a[2]=9, so 9+1 = 10 */

    n = a;			/* stores a[0]'s address */
    printf("address in n=%p, value there is=%d\n", n, *n);
    n++;			/* pointer arithmetic, goes to a[1] */
    printf("address in n=%p, value there is=%d\n", n, *n);


    return (0);
}
