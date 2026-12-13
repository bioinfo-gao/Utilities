#include<stdio.h>
#include<stdlib.h>

int main(void)
{
    FILE *fp;
    int i;
    if ((fp = fopen("JJJ", "wb")) == NULL) {
	printf("Failed to open test file to write.\n");
	exit(1);
    }
    for (i = 1; i <= 20; i++)
	fwrite(&i, sizeof(int), 1, fp);
    fclose(fp);
    return 0;
}
