#include <stdio.h>

int main(void)
{
    int x, y, z, m = 0, n = 1000;

    for (x = 1; x <= n; x++)
	for (y = x; y <= n; y++)
	    for (z = y; z <= n; z++)
		if (x * x + y * y == z * z)
		    printf("%2d.    %2d %2d %3d\n", ++m, x, y, z);

    return 0;
}
