#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int b[3] = { 8, 3, 4 }, c[3] = {
    1, 7, 2};
    int a[2][3] = { {8, 3, 4}, {1, 7, 2} };
    int i, j;

    for (i = 0; i < 3; i++)
	printf("%d ", b[i]);
    printf("\n");

    for (i = 0; i < 3; i++)
	printf("%d ", c[i]);
    printf("\n");

    for (i = 0; i < 2; i++) {
	for (j = 0; j < 3; j++)
	    printf("%d ", a[i][j]);
	printf("\n");
    }

    return 0;
}
