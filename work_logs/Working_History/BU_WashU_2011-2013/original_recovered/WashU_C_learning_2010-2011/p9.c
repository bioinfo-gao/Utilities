#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int a[2][3] = { {8, 3, 4}, {1, 7, 2} }, *p = &a[0][0];
    int i, j;

    for (i = 0; i < 2; i++) {
	for (j = 0; j < 3; j++)
	    printf("%d ", a[i][j]);
	printf("\n");
    }

    for (i = 0; i < 2; i++) {
	for (j = 0; j < 3; j++)
	    printf("%d ", *(a[i] + j));
	printf("\n");
    }

    printf("%d %d %d %d\n", a[0][0], *a[0], *(a[0] + 0), **a);	/* all print out 8 */
    printf("%d %d %d %d\n", a[1][0], *a[1], *(a[1] + 0), **(a + 1));	/* all print out 1 */
    printf("%d %d %d\n", a[1][2], *(a[1] + 2), *(*(a + 1) + 2));	/* all print out 2 */

    for (i = 0; i < 2; i++) {
	for (j = 0; j < 3; j++)
	    printf("%d ", *(*(a + i) + j));
	printf("\n");
    }

    for (i = 0; i < 6; i++)
	printf("%d ", *(p + i));

    printf("\n");

    return 0;
}
