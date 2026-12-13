#include <stdio.h>
#include <stdio.h>

int main(void)
{
    int *n, m = 2, a[4] = { 3, 5, 9, 7 };	/*   *n is now a pointer to an int 
						   n will contain another int's 
						   address                         */
    float x;

    n = &m;			/*   put the address of m into n     */

    printf("*n=%d, m=%d\n", *n, m);	/* the value pointed to by *n, 2 2 */
    printf("n=%p, &m=%p\n", n, &m);	/* the address held by n, which is m's address */

    printf("&n=%p\n", &n);	/* the address of n */

    printf("&a[0]=%p, a[0]=%d\n", &a[0], a[0]);	/* address and value of a[0] */
    printf("&a[1]=%p, a[1]=%d\n", &a[1], a[1]);	/* address and value of a[1] */
    printf("&a[2]=%p, a[2]=%d\n", &a[2], a[2]);	/* address and value of a[2] */
    printf("&a[3]=%p, a[3]=%d\n", &a[3], a[3]);	/* address and value of a[3] */

    n = &a[0];
    printf("n=%p, *n=%d\n", n, *n);	/* address and value of the 3 */

    n++;			/* pointer arithmetic, adds one
				   memory space, not just "1" */
    printf("n=%p, *n=%d\n", n, *n);	/* address and value of the 5 */

    n = a;			/* n to the beginning of a[]
				   same as &a[0] */
    printf("n=%p, *n=%d\n", n, *n);	/* address and value of the 3 */

    n = a + 2;			/* n to 2 past the beginning of a[]
				   same as &a[2] */
    printf("n=%p, *n=%d\n", n, *n);	/* address and value of the 9 */

/* n = &x;                                         error: n cannot point to float */

    return (0);
}
