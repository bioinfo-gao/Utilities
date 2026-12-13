#include <stdio.h>
void inc_count(int *count_ptr)
{
    (*count_ptr)++;
    printf("count is %d\n", *count_ptr);

}

int main()
{
    int count = 0;
    while (count < 0) {
	inc_count(&count);
	printf("count is %d\n", count);
    }
    return 0;
}
