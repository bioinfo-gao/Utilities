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
    for (i = 0; i < 9; i++) {
	for (j = i + 1; j < 10; j++) {
	    if (a[i] < a[j])
		swap(&a[i], &a[j]);
	}
    }
}

int main(void)
{
    FILE *fp_in;
    int i, a[10];
    fp_in = fopen("numbers", "r");
    if (fp_in == NULL) {
	printf("Failed to open file numbers.\n");
	exit(1);
    }
    for (i = 0; i < 10; i++) {
	fscanf(fp_in, "%d", a + i);
    }
    fclose(fp_in);

    sorter(a);
    printf("\n Descending order:\n");
    for (i = 0; i < 10; i++)
	printf("%d ", *(a + i));
    printf("\n");
    return 0;
}
