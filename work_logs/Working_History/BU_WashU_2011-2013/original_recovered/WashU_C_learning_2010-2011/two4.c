#define MINIMUN2(a, b) (((a) < (b)) ? (a):(b))
#include  <stdio.h>
char line[255];
float a, b;
int main(void)
{
    while (1) {
	printf("Enter the two numbers to be compare or q to quit: ");
	fgets(line, sizeof(line), stdin);
	if (strcmp(line, "q") == 0 || strcmp(line, "Q") == 0)
	    continue;
	sscanf(line, "%f %f", &a, &b);
	printf("The smallest of the two numbers is %f\n", MINIMUN2(a, b));
    }
    return 0;
}
