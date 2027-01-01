// Measure one pinned-host allocation. There is no pass size in Design Spec v0.6.
// cudaHostAlloc is the CUDA runtime call. The flag cudaHostAllocDefault is 0.
// https://docs.nvidia.com/cuda/cuda-runtime-api/group__CUDART__MEMORY.html
#include <cuda_runtime.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    unsigned long long mb = 1;
    if (argc > 1) {
        mb = strtoull(argv[1], NULL, 10);
    }
    size_t bytes = (size_t)mb * 1024ull * 1024ull;
    void *ptr = NULL;
    cudaError_t err = cudaHostAlloc(&ptr, bytes, cudaHostAllocDefault);
    if (err == cudaSuccess) {
        printf("ok bytes=%zu\n", bytes);
        cudaFreeHost(ptr);
        return 0;
    }
    printf("fail bytes=%zu status=%s\n", bytes, cudaGetErrorString(err));
    return 1;
}
