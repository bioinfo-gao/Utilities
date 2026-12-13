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
    int i, look_id, found = -1;
    FILE *roster;

    roster = fopen("roster", "rb");	/* read everything into the structure */
    fread(students, sizeof(struct student), N, roster);
    fclose(roster);

    printf("Enter a ID to search for\n");
    scanf("%d", &look_id);

    for (i = 0; i < N; i++)
	if (students[i].id == look_id) {
	    found = i;
	    break;
	}

    if (found == -1)
	printf("Can't find ID %d\n", look_id);
    else {
	printf("%-30s %2s  %06d  %.2f\n", students[found].name,
	       students[found].division, students[found].id,
	       students[found].gpa);
	printf("Enter new GPA: ");
	scanf("%f", &students[found].gpa);
    }

    roster = fopen("roster", "wb");	/* write the updated structure back to the file */
    fwrite(students, sizeof(struct student), N, roster);
    fclose(roster);

    return (0);
}
