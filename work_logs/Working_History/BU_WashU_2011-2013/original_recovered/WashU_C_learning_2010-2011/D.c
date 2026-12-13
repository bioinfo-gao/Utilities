/*mic.c   */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main(void)
{
    int i, n, *p;
    srand(time(NULL));

    printf("How many numbers?\n");
    scanf("%d", &n);

    p = (int *) malloc(n * sizeof(int));
    if ((p = (int *) malloc(n * sizeof(int))) == NULL) {
	printf("Not enough memory\n");
	exit(1);
    }

    printf("Before:\n");	/* malloc does not initialize to 0's */
    for (i = 0; i < n; i++) {
	printf("%4d", p[i]);
	if (i % 10 == 9)
	    printf("\n");
    }
    if (i % 10 != 0)
	printf("\n");

    for (i = 0; i < n; i++)
	p[i] = rand() % 100 + 1;

    printf("After:\n");
    for (i = 0; i < n; i++) {
	printf("%4d", p[i]);
	if (i % 10 == 9)
	    printf("\n");
    }
    if (i % 10 != 0)
	printf("\n");

    free(p);

    return 0;
}
