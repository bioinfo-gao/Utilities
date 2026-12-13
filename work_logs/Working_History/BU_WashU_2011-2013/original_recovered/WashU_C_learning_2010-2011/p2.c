#include <stdio.h>
int i;
char states[3][10];


int main(void)
{
    strcpy(states[0], "Missouri");
    strcpy(states[1], "Colorado");
    strcpy(states[2], "Nebraska");


    printf("%-20s \n", states[2]);
    return 0;
}
