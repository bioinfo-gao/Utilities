/* CS575 Operating Systems
 Implement my own shell
 author Zhen Gao
 Oct 11st, 2012 */
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>

const MAX_NUM = 20
const BUFFER_SIZE = 10

//define a global pthread mutex
pthread_mutex_t count_mutex;
pthread_cond_t count_cond;

//declare an array to store items
int ia[BUFFER_SIZE] = {0};
int start = 0;
int occupied = 0;
int num_consumers; 
int num_producers; 

int produce(int elem)
{
	int end = (start + occupied) % BUFFER_SIZE;
	
	if (occupied>= BUFFER_SIZE) 
		printf("The buffer is full, please stop producing more items!\n");
           
        int m, n;
        printf("The %d buffer slots are used in current", occupied);
            for (m=start; m<(start+count); m++) {
                n = m % BUFFER_SIZE;
                printf("%d, ", ia[n]);
            }
            printf("\n");
            
            exit(-1);
        } else {
            pthread_cond_wait(&count_cond, &count_mutex);
        }
	}
    ia[end] = elem;
    occupied ++;
    pthread_cond_signal(&count_cond);
}

int consume()
{
    if (occupied<= 0) {
        printf("No item left, please stop consuming !\n");
        pthread_cond_wait(&count_cond, &count_mutex);
    }
    occupied --;
    pthread_cond_signal(&count_cond);
}

void producer(void *threadid)
{
    int randnum;
    int rear;
    
    pthread_mutex_lock(&count_mutex);
    srand(time(0)); //seed
    produce(rand() % 100 + 1);
    rear = (start + occupied - 1) % BUFFER_SIZE;
    
    printf("Thread %d produce %d in buffer %d, current number of items is %d \n", (int)(threadid), item_val, rear, count);
    pthread_mutex_unlock(&count_mutex);
    pthread_exit(NULL);
}

void consumer(void *threadid)
{
    int item_val;
    //consumer comes in
    
    pthread_mutex_lock(&count_mutex);
    consume();
    item_val = ia[start];

    printf("Thread %d consume item %d in buffer %d, current number of items is %d \n", (int)(threadid), item_val, start, count);
    start = (start + 1) % BUFFER_SIZE;
    pthread_mutex_unlock(&count_mutex);
    pthread_exit(NULL);
}

int main (int argc, char *argv[])
{
	//declare a thread array
	pthread_t threads[MAX_NUM];
	int i, status;
    int draw; // either 0 or 1, if 0, producer created; otherwise, consumer created.
	
	//initialize the pthread mutex
	pthread_mutex_init(&count_mutex, NULL);
	pthread_cond_init(&count_cond, NULL);
	
	//set random seed
	srand(time(0));
	
	//random the number of consumers, which is <= 10
	num_consumers = rand() % 11;
	num_producers = MAX_NUM - num_consumers;
	
	printf("Number of producer: %d, Number of consumer: %d \n", num_producers, num_consumers);
    
	//create a pool of threads
	for(i=0; i < MAX_NUM; i++)
	{
        draw = rand() % 2;
        
        if (draw == 0) {
            if (num_producers > 0) {
                //printf("Creating thread %d\n", i);
                if (pthread_create(&threads[i], NULL, producer, (void *)i) != 0)
                {
                    perror("pthread create error!\n");
                    exit(-1);
                }
                num_producers--;
            } else {
                i--;
            }
        } else {
            if (num_consumers > 0) {
                //printf("Creating thread %d\n", i);
                if (pthread_create(&threads[i], NULL, consumer, (void *)i) != 0)
                {
                    perror("pthread create error!\n");
                    exit(-1);
                }
                num_consumers--;
            } else {
                i--;
            }
        }
	}
    
    //now wait untile there are no more requests to process
	for(i=0; i < MAX_NUM; i++)
	{
        pthread_join(threads[i], (void **)&status);
	}
    
    //print out all items left in the array
    int m, n;
    
    printf("There are still %d items left in the buffer: ", count);
    for (m=start; m<(start+count); m++) {
        n = m % BUFFER_SIZE;
        printf("%d, ", ia[n]);
    }
    printf("\n");

	//destroy the mutex object
	pthread_cond_destroy(&count_cond);
	pthread_mutex_destroy(&count_mutex);
    
    pthread_exit(NULL);
}
