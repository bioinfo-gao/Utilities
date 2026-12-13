
#define MINIMUN2(a, b) (((a) < (b)) ? (a):(b))
#include  <stdio.h>
int count = 0;
char line[255];
float a, b;
int main(void)
{
    while (count < 5) {
	printf("Enter the two numbers to be compare or q to quit: ");
	fgets(line, sizeof(line), stdin);
	sscanf(line, "%f %f", &a, &b);
	printf("The smallest of the two numbers is %f\n", MINIMUN2(a, b));
	++count;
    }
    return 0;
}
