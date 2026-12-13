#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>

#define NUM_THREADS			20
#define MAX_BUFFER_SIZE		10

//define a global pthread mutex
pthread_mutex_t count_mutex;
pthread_cond_t count_cond;

//declare an array to store items
int ia[MAX_BUFFER_SIZE] = {0};
int size = MAX_BUFFER_SIZE;
int start = 0;
int count = 0;
int num_con; //number of consumers
int num_pro; //number of producers

int produce(int elem)
{
	int end = (start + count) % size;
	
	while (count >= size) {
		printf("The item array is full, producer must wait!\n");
        
        //if the array is full and no more consumers coming in, then terminates the program
        if (num_con <= 0) {
            printf("The item array is full, no more consumer is in queue!\n");
            
            int m, n;
            
            printf("There are still %d items left in the buffer: ", count);
            for (m=start; m<(start+count); m++) {
                n = m % size;
                printf("%d, ", ia[n]);
            }
            printf("\n");
            
            exit(-1);
        } else {
            pthread_cond_wait(&count_cond, &count_mutex);
        }
	}
    ia[end] = elem;
    count ++;
    pthread_cond_signal(&count_cond);
}

int consume()
{
    while (count <= 0) {
        printf("The item array is empty, consumer must wait!\n");
        pthread_cond_wait(&count_cond, &count_mutex);
    }
    count --;
    pthread_cond_signal(&count_cond);
}

// producers
void producer(void *threadid)
{
    int randnum;
    int item_val;
    int rear;
    
    //set random seed
    srand(time(0));
    
    pthread_mutex_lock(&count_mutex);
    
    item_val = rand() % 100 + 1;
    produce(item_val);
    rear = (start + count - 1) % size;
    
    printf("Thread %d produce %d in buffer %d, current number of items is %d \n", (int)(threadid), item_val, rear, count);
    pthread_mutex_unlock(&count_mutex);
    pthread_exit(NULL);
}

// consumers
void consumer(void *threadid)
{
    int item_val;
    //consumer comes in
    
    pthread_mutex_lock(&count_mutex);
    consume();
    item_val = ia[start];

    printf("Thread %d consume item %d in buffer %d, current number of items is %d \n", (int)(threadid), item_val, start, count);
    start = (start + 1) % size;
    pthread_mutex_unlock(&count_mutex);
    pthread_exit(NULL);
}

int main (int argc, char *argv[])
{
	//declare a thread array
	pthread_t threads[NUM_THREADS];
	int i, status;
    int draw; // either 0 or 1, if 0, producer created; otherwise, consumer created.
	
	//initialize the pthread mutex
	pthread_mutex_init(&count_mutex, NULL);
	pthread_cond_init(&count_cond, NULL);
	
	//set random seed
	srand(time(0));
	
	//random the number of consumers, which is <= 10
	num_con = rand() % 11;
	num_pro = NUM_THREADS - num_con;
	
	printf("Number of producer: %d, Number of consumer: %d \n", num_pro, num_con);
    
	//create a pool of threads
	for(i=0; i < NUM_THREADS; i++)
	{
        draw = rand() % 2;
        
        if (draw == 0) {
            if (num_pro > 0) {
                //printf("Creating thread %d\n", i);
                if (pthread_create(&threads[i], NULL, producer, (void *)i) != 0)
                {
                    perror("pthread create error!\n");
                    exit(-1);
                }
                num_pro--;
            } else {
                i--;
            }
        } else {
            if (num_con > 0) {
                //printf("Creating thread %d\n", i);
                if (pthread_create(&threads[i], NULL, consumer, (void *)i) != 0)
                {
                    perror("pthread create error!\n");
                    exit(-1);
                }
                num_con--;
            } else {
                i--;
            }
        }
	}
    
    //now wait untile there are no more requests to process
	for(i=0; i < NUM_THREADS; i++)
	{
        pthread_join(threads[i], (void **)&status);
	}
    
    //print out all items left in the array
    int m, n;
    
    printf("There are still %d items left in the buffer: ", count);
    for (m=start; m<(start+count); m++) {
        n = m % size;
        printf("%d, ", ia[n]);
    }
    printf("\n");

	//destroy the mutex object
	pthread_cond_destroy(&count_cond);
	pthread_mutex_destroy(&count_mutex);
    
    pthread_exit(NULL);
}