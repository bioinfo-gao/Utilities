#include <time.h>
#include <stdio.h>

int main(void)
{
    int i, n = 100, die1, die2, dice, count[13];

    srand(time(NULL));

    for (i = 2; i <= 12; i++)
	count[i] = 0;
    for (i = 1; i <= n; i++) {
	die1 = rand() % 6 + 1;
	die2 = rand() % 6 + 1;
	dice = die1 + die2;
	printf("%d+%d =%2d  ", die1, die2, dice);
	if (i % 10 == 0)
	    printf("\n");
	count[dice]++;
    }

    for (i = 2; i <= 12; i++)
	printf("%2d: %2d\n", i, count[i]);

    return 0;
}
