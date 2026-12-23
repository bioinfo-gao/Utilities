#include<stdio.h>
int main(){
    int c;
    printf("Hello world!, please enter any string\n");
    while((c=getchar())!=EOF){
    putchar(c);}
    system("pause");
    return 0;
    }
