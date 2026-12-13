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
    int i, j;
    float total_gpa = 0, ave_gpa;
    struct student temp;
    FILE *roster;
    roster = fopen("roster", "rb");
    fread(students, sizeof(struct student), N, roster);
    for (i = 0; i < N - 1; i++)
	for (j = i + 1; j < N; j++)
	    if (students[i].gpa < students[j].gpa) {
		temp = students[i];
		students[i] = students[j];
		students[j] = temp;
	    }
    for (i = 0; i < N; i++)
	printf("%-30s %2s  %06d  %.2f\n", students[i].name,
	       students[i].division, students[i].id, students[i].gpa);
    for (i = 0; i < N; i++) {
	total_gpa += students[i].gpa;
    }
    ave_gpa = total_gpa / N;
    printf("The average gpa is %f\n", ave_gpa);

    return 0;
}
