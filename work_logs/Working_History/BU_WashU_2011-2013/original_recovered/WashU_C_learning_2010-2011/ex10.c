#include <stdio.h>

struct student {
    char name[30];
    char division[3];
    int id;
    float gpa;
} students[100];

int main(void)
{
    int i, n, m;
    FILE *roster;

    roster = fopen("roster", "rb");	/* rb - "read binary" */
    fseek(roster, 0, SEEK_END);	/* go to the end of the file */
    m = ftell(roster);		/* tells what position we're at in file (1320) */
    n = m / sizeof(struct student);	/* divide 1320/44, figure out we have 30 records */
    fseek(roster, 0, SEEK_SET);	/* go back to the beginning before reading */

    printf("found %d records.\n", n);

    fread(students, sizeof(struct student), n, roster);

    for (i = 0; i < n; i++)
	printf("%-30s %2s  %06d  %.2f\n", students[i].name,
	       students[i].division, students[i].id, students[i].gpa);

    return (0);
}
