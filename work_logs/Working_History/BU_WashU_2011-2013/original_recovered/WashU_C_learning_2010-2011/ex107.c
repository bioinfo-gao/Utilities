#include <stdio.h>

#define N 30

struct student {
    char name[30];
    char division[3];
    int id;
    float gpa;
} students[N];

int main(void)
{
    int i;
    FILE *roster;

    roster = fopen("roster", "rb");	/* rb - "read binary" */
    fread(students, sizeof(struct student), N, roster);

    for (i = 0; i < N; i++)
	printf("%-30s %2s  %06d  %.2f\n", students[i].name,
	       students[i].division, (students + i)->id, students[i].gpa);

    return (0);
}
