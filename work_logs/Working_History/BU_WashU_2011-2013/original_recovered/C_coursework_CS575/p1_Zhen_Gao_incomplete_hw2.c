/*  CS575 Operating Systems
 Implement my own shell
 author name Zhen Gao
 date 10/09/2012 */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <ctype.h>
#include <errno.h>
//Define constants
#define MAXLINE 1024
#define MAXARGS 20
#define PROMPT "myshell> "
#define HISTSIZE 10 //history size

int parsecmd(const char *cmdline, char *arglist[]) {
  static char array[MAXLINE]; /* holds local copy of command line */
  char *buf = array;          /* ptr that traverses command line */
  char *delim;                /* points to first space delimiter */
  int argc;                   /* number of args */
  int bg;                     /* background job? */
  strncpy(buf, cmdline, strlen(cmdline)+1);
  buf[strlen(buf)-1] = ' ';  /* replace trailing '\n' with space */
  while (*buf && (*buf == ' ')) /* ignore leading spaces */
    buf++;
  /* Build the arglist list */
  argc = 0;
  // based on delimiter " "(space), separate the commandline into arglist
  while ((delim = strchr(buf, ' ')) && (argc < MAXARGS - 1)) {
    arglist[argc++] = buf;
    *delim = '\0';
    buf = delim + 1;
    while (*buf && (*buf == ' ')) /* ignore spaces */
      buf++;
  }
  arglist[argc] = NULL;
  return argc;
}

int main(int argc, char *argv[])
{
  char mystring[MAXLINE], *token[MAXLINE];
  int n,hist,pid,status,childCount;
while(1){
  // print the prompt using printf()/fprintf()
  printf("Please enter your command afer prompt, \"finished\" means quit\n");
  printf(PROMPT);
  // get a commandline from the console
  // using fgets()
  fgets(mystring, sizeof(mystring),stdin);
  printf("%s\n", mystring);
  mystring[strlen(mystring)-1]='\0';
  if (strcmp(mystring,"finished")==0)
       break;
  char *cmdlist[MAXLINE];
  parsecmd(mystring,cmdlist);
  if((pid=fork())==0){
      if (execvp(token[0], token==-1)){
      printf("Not founded!\n");
    }
    childCount++;
  }
    for(n=0,n<childCount,n++){
    wait(&status);
    }   
    hist++;
}  
return 0;
}


