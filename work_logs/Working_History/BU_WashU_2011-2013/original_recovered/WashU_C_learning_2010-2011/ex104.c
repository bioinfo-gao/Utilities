#include <stdio.h>
#include<stdlib.h>
int main(void)
{
    FILE *fp_in;
    int i, n;
    fp_in = fopen("numbers", "r");
    if (fp_in == NULL) {
	printf("Failed to open file number.\n");
	exit(1);
    }
    for (i = 0; i < 10; i++) {
	fscanf(fp_in, "%d", &n);
	printf("%d\n", n);
    }
    fclose(fp_in);
    return 0;
}
