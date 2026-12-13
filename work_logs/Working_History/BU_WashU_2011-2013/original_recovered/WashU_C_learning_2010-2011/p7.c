




















  /* q is allocated an address and 5 float spaces of memory */


  /* sets 5 zeros for q[0] - q[4] */









/* Demonstrates dynamic memory allocation */
#include <stdio.h>
#include <stdlib.h>
int main(void)
{
    /* a is allocated an address and memory */
    float a[5] = { 4.5, -3.22, 8.432, 8.1, 6.2 }, *p, *q;
    int i;
    srand(time(NULL));
    /* p is allocated an address and a's memory */
    p = a;
    for (i = 0; i < 5; i++)
	printf("%f ", a[i]);
    printf("\n");
    for (i = 0; i < 5; i++)
	printf("%f ", p[i]);
    printf("\n");
    /* q is allocated an address and 5 float spaces of memory */
    q = calloc(5, sizeof(float));
    /* sets 5 zeros for q[0] - q[4] */
    for (i = 0; i < 5; i++)
	printf("%f ", q[i]);
    printf("\n");
    printf("sizeof float is: %d\n", sizeof(float));
    for (i = 0; i < 5; i++)
	q[i] = rand() / 100.0;
    for (i = 0; i < 5; i++)
	printf("%.3f ", q[i]);
    printf("\n");
    free(q);
    /* should not do this because q is deallocated, q values could be re-used by another calloc */
    for (i = 0; i < 5; i++)
	printf("%.3f ", q[i]);
    printf("\n");
    return 0;
}
