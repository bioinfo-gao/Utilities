/*
 CS575 Operating Systems
 Implement my own shell
 author Jingsheng Zhang
 Oct 1st, 2012
 */

//Header files needed 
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

int histIn=0;
char histCmd[HISTSIZE][20]={{" "}};

int main(int argc, char *argv[])
{
	int pid, numChildren;
	int i,j,k;
	int status;

  
  // you will need a while/for loop to repeatedly 
  // do the following things:
  while(1)
  {
  
  // print the prompt using printf()/fprintf()
      printf(PROMPT);
      
  // get a commandline from the console
  // using fgets()
      char storecmd[MAXLINE];
      if (fgets(storecmd, MAXLINE, stdin) != NULL)
      {
      
  // parse the command by calling the following 
  // parse function parseCmd()
      	char *token[MAXLINE];
      	parsecmd(storecmd, token);
      	
      	if (histIn == 10)
      	{
      		for (k=0;k<9;k++)
      		{
      			strcpy(histCmd[k], histCmd[k+1]);
      		}
      		strcpy(histCmd[9], token[0]);
      		histIn = 9;
      	} else {
      		strcpy(histCmd[histIn], token[0]);
      	}

  // handle the special command such as exit, history and cd
  // implement cd using chdir()
      	if(strcmp(token[0],"cd") == 0)
      	{
          if(chdir(token[1]) == -1)
          {
          	printf("%s No such file or directory\n",token[1]);
          } else {
          	printf("Current directory: %s\n",token[1]);
          }
      	} else if (strcmp(token[0],"history") == 0)
      	{
      		for (j=0; j<HISTSIZE; j++)
      		{
      			printf("%d",j);
      			printf(" %s\n",histCmd[j]);
      		}
      	} else if (strcmp(token[0],"exit") == 0)
      	{
      		return 0;
      	} else
      	{
 	
  // otherwise, fork a child using fork()
      		if ((pid = fork()) == 0) {
      
  // execute the command in the child process 
  // using execvp()
      			if (execvp(token[0], token) == -1)
      			{
      				puts("command not found");
      			};
      		}
      			numChildren++;
      	
  // wait child process to finish in the parent process 
  // using wait()/waitpid() if the child process is not 
  // a background job 
        	
      			for (i=0; i<numChildren; i++) {
      				wait(&status);
      			}
      		//}	
      	} 
  		histIn++;
  		
  // check the fork/exec/wait example we show in the class.
  // use command "man" to check how to use the library functions 
  // or system call mentioned above
      }
      
  }
  return 0;
}

/* 
 * parsecmd - Parse the command line and build the argv array.
 * Return the number of arguments.
 *
 * The command is parsed through the delimiter space " ". 
 * You may need to modify this function to support background job & symbol,
 * and input/output redirect symbol <, > | 
 * Be aware that there may no space between these symbols and 
 * other parts of the command e.g. ls>lsout, emacs&
 */
int parsecmd(const char *cmdline, char *arglist[]) 
{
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
    while (*buf && (*buf == '&'))
      bg++;
  }
  arglist[argc] = NULL;
  return argc;
  
}


/*
To compile this file, in any terminal, type:
gcc myshell.c -o mysh
This will generate an executable file mysh. To start your shell, type:
./mysh
Currently, nothing will output because it hasn't been implement. 
 */
