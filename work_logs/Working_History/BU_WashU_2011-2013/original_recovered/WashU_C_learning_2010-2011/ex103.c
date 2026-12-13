#include<stdio.h>
#include<stdlib.h>
#include<time.h>

int main(void)
{
    FILE *fp_out;
    int i, n;
    fp_out = fopen("numbers", "w");
    srand(time(NULL));
    for (i = 0; i < 10; i++) {
	n = rand() % 1000 + 1;
	fprintf(fp_out, "%d\n", n);
    }
    fclose(fp_out);
    return 0;
}
