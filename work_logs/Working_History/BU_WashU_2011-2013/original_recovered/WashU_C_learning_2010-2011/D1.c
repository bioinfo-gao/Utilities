#include <stdio.h>
#include <math.h>
struct course {
    char title[20];
    int num;
};
int main(void)
{
    struct course course[3] = { {"C programming", 41}, {"Calculus", 220},
    {"Probaility", 19}
    };
    int i;
    for (i = 0; i < 3; i++)
	printf("%-20s %3d\n", course[i].title, course[i].num);
    return 0;
}
