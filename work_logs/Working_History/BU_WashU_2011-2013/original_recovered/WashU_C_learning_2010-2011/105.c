
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    FILE *fp_in;
    int i, n;

    fp_in = fopen("numbers", "r");	/* existing file to be read */
    if (fp_in == NULL) {
	printf("Failed to open file numbers.\n");
	exit(1);
    }

    for (i = 0; i < 100; i++) {
	fscanf(fp_in, "%d", &n);
	if (feof(fp_in))
	    break;
	printf("%d\n", n);
    }

    fclose(fp_in);		/* closes files, saves it, makes it inaccessible */
    return 0;
}
