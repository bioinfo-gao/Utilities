#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <string.h>
char line[100], word[20];
char verb[20][15];
char noun[20][15];
int main()
{
    printf("Please print a noun or verb");
    fgets(line, sizeof(line), stdin);
    sscanf(line, "%s", &word);
    FILE *fp_verb;
    FILE *fp_noun;

    fp_verb = fopen("verb.txt", "r");
    fp_noun = fopen("noun.txt", "r");
    for (i = 0; i < 20; i++) {
    }
    fclose(fp_verb);
    fclose(fp_noun);

    return 0;
}
