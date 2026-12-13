#include <stdio.h>
int factorial(int n)
{
    int result = 1;
    int i;
    for (i = 1; i <= n; ++i)
	result = result * i;
    return result;
}

int main()
{
    int x;
    x = factorial(7);
    printf("%d\n", x);
    return 0;
}
