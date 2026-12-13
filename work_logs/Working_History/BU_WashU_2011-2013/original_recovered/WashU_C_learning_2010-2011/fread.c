#include <stdio.h>
int main(void)
{
    FILE *stream;
    char msg[] = "this is a test";
    char buf[20];
    if ((stream = fopen("DUMMY.FIL", "w+")) == NULL) {
	fprintf(stderr, "Cannot open output file.\n");
	return 1;
    }
    fwrite(msg, strlen(msg) + 1, 1, stream);
    fseek(stream, 0, SEEK_SET);
    fread(buf, strlen(msg) + 1, 1, stream);
    printf("%s\n", buf);
    fclose(stream);
    return 0;
}
