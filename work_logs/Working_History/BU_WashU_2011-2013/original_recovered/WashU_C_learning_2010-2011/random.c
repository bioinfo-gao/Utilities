#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <string.h>
char line[100];
char good[4][100];
char bad[4][100];
int main()
{
    strcpy(good[0], "very good!");
    strcpy(good[1], "Excellent!");
    strcpy(good[2], "Nice Work!");
    strcpy(good[3], "Keep up the good work");

    strcpy(bad[0], "No,please try again!");
    strcpy(bad[1], "Wrong,try once more");
    strcpy(bad[2], "Don't give up");
    strcpy(bad[3], "No, keep trying");

    int x, y, answer, k, j;
    srand((unsigned int) time(0));
    x = 1 + (rand() % 10);
    y = 1 + (rand() % 10);
    printf("How much is %-d times %-d ?  ", x, y);
    fgets(line, sizeof(line), stdin);
    sscanf(line, "%d", &answer);
    if (answer == x * y) {
	k = rand() % 4;
	printf("%s ", good[k]);
    } else {
	j = rand() % 4;
	printf("%s ", bad[j]);
    }
    printf("\n");
    return 0;
}
