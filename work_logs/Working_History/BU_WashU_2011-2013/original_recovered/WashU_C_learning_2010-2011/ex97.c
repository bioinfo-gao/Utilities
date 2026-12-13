#include <stdio.h>
#include <math.h>
int main(void)
{
    struct point {
	float x;
	float y;
    };
    struct point a, b, origin;
    float dist1, dist;
    a.x = 4.2000;
    a.y = 5.3000;
    b.x = a.x + 1;
    b.y = a.y + 2;
    origin.x = 0;
    origin.y = 0;
    dist1 = ((pow(a.x - b.x, 2) + pow(a.y - b.y, 2)));
    dist = pow(dist1, 2);
    printf("distance from (%.1f,%.1f) to (%.1f,%.1f) is %.2f\n", a.x, a.y,
	   b.x, b.y, dist);
    return 0;
}
