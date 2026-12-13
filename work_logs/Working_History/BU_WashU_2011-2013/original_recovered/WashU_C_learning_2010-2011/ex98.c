#include <stdio.h>
#include <math.h>

struct person {			/* typically make the struct definition global */
    char name[20];
    int age;
    float pay;
};

int main(void)
{
    struct person people[3] = { {"Mike", 41, 5.55}, {"Tom", 22, 12.50},
    {"Joe", 19, 2.13}
    };
    int i;

    for (i = 0; i < 3; i++)
	printf("%-20s %2d $%5.2f\n", people[i].name, people[i].age,
	       people[i].pay);

    return (0);
}
