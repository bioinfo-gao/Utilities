#include <stdio.h>
void swap(int *x, int *y)
{
    int temp;
    temp = *x;
    *x = *y;
    *y = temp;
}

void sorter(int *a)
{
    int i, j;
    for (i = 0; i < 4; i++) {
	for (j = i + 1; j < 5; j++) {
	    if (a[i] < a[j])
		swap(&a[i], &a[j]);
	}
    }
}

int main(void)
{
    int i, a[5];
    printf("\n Enter five integers:\n");
    for (i = 0; i < 5; i++)
	scanf("%d", a + i);
    sorter(a);
    printf("\n Descending order:\n");
    for (i = 0; i < 5; i++) {
	printf("%-8d", *(a + i));
    }
    printf("\n");
    return 0;
}
