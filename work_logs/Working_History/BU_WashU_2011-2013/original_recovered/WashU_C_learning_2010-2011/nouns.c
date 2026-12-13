#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <string.h>
char line[100];
char verbs[20][12];
char nouns[20][12];
int main()
{
    strcpy(verbs[0], "move");
    strcpy(verbs[1], "fly");
    strcpy(verbs[2], "transfer");
    strcpy(verbs[3], "flow");
    strcpy(verbs[4], "flash");
    strcpy(verbs[5], "change");
    strcpy(verbs[6], "stepdown");
    strcpy(verbs[7], "immigrate");
    strcpy(verbs[8], "blow");
    strcpy(verbs[9], "hit");
    strcpy(verbs[10], "heatup");
    strcpy(verbs[11], "cooldown");
    strcpy(verbs[12], "shower");
    strcpy(verbs[13], "wash");
    strcpy(verbs[14], "trunon");
    strcpy(verbs[15], "trunoff");
    strcpy(verbs[16], "lightup");
    strcpy(verbs[17], "lift");
    strcpy(verbs[18], "flow");
    strcpy(verbs[19], "catch");

    strcpy(nouns[0], "man");
    strcpy(nouns[1], "cat");
    strcpy(nouns[2], "dog");
    strcpy(nouns[3], "water");
    strcpy(nouns[4], "meat");
    strcpy(nouns[5], "sky");
    strcpy(nouns[6], "oak");
    strcpy(nouns[7], "immigration");
    strcpy(nouns[8], "ball");
    strcpy(nouns[9], "gun");
    strcpy(nouns[10], "heat");
    strcpy(nouns[11], "ice");
    strcpy(nouns[12], "flower");
    strcpy(nouns[13], "wall");
    strcpy(nouns[14], "trunk");
    strcpy(nouns[15], "pig");
    strcpy(nouns[16], "light");
    strcpy(nouns[17], "lifter");
    strcpy(nouns[18], "car");
    strcpy(verbs[19], "catch");


    FILE *fp_out;
    int i, n, c;
    fp_out = fopen("verb.txt", "w");
    ut;
    int i, n, c;
    fp_out = fopen("verb.txt", "w");
    if (fp_out == NULL) {
	printf(" Failed to open file numbers to write.\n");
	exit(1);
    }
    for (i = 0; i < 20; i++) {
	fprintf(fp_out, "%s  ", verbs[i]);
    }
    fclose(fp_out);

    if (fp_out == NULL) {
	printf(" Failed to open file numbers to write.\n");
	exit(1);
    }
    for (i = 0; i < 20; i++) {
	fprintf(fp_out, "%s  ", verbs[i]);
    }
    fclose(fp_out);

    fp_out = fopen("nouns.txt", "w");
    if (fp_out == NULL) {
	printf(" Failed to open file numbers to write.\n");
	exit(1);
    }
    for (i = 0; i < 20; i++) {
	fprintf(fp_out, "%s  ", nouns[i]);
    }
    fclose(fp_out);

    return 0;
}
