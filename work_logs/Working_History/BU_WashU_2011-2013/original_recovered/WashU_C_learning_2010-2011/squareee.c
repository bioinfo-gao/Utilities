

#define SQ(x) ((x)*(x))
#include  <stdio.h>
int main(void)
{
    printf("The square of 5 is %f\n", SQ(5.0));
    printf("The square of 2.4 is %f\n", SQ(2.4));
    printf("The square of 4+2 is %f\n", SQ(4.0 + 2.0));
    return 0;
}
