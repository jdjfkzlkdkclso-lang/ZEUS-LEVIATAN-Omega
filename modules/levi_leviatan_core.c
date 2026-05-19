#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <unistd.h>

#define MULTIPLIER 8

void *hyper_process(void *arg) {
    volatile unsigned long long i;
    // Ciclo de carga predictiva
    for(i=0; i<0x7FFFFF; i++);
    return NULL;
}

int main() {
    long logical_cores = sysconf(_SC_NPROCESSORS_ONLN) * MULTIPLIER;
    pthread_t *threads = malloc(logical_cores * sizeof(pthread_t));
    
    for(long i=0; i<logical_cores; i++) {
        pthread_create(&threads[i], NULL, hyper_process, (void*)i);
    }
    for(long i=0; i<logical_cores; i++) {
        pthread_join(threads[i], NULL);
    }
    
    free(threads);
    puts("\033[1;35m[LEVIATÁN-TAIGER] SINCRONIZACIÓN CUÁNTICA PERFECTA ALCANZADA\033[0m");
    return 0;
}
