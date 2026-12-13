nclude < stdio.h >
#include<stdlib.h>
int main(void)
{
    FILE *fp;
    int i a[20];
    if ((fp = fopen("numbers", "rb")) == NULL) {
	printf("Failed to open test file to write.\n");
	exit(2);
    }
    fread(a, sizeof(int), 20, fp);
    for (i = 1; i <= 20; i++)
	printf("%d\n", *(a + i));
    fclose(fp);
    return 0;
}

~
