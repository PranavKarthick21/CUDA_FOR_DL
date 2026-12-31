#include <cstdio>
#include <cuda_runtime.h>
#include "helper.hpp"


#define CUDA_CHECK(call)                                                     \
    do {                                                                     \
        cudaError_t status = (call);                                         \
        if (status != cudaSuccess) {                                         \
            std::fprintf(stderr, "%s: %s\n", #call, cudaGetErrorString(status)); \
            return 1;                                                        \
        }                                                                    \
    } while (0)

int main() {
    constexpr int M = 2, N = 2, K = 3;
    const float A[M * K] = {1, 2, 3, 4, 5, 6};
    const float B[K * N] = {7, 8, 9, 10, 11, 12};
    float C[M * N];

    float *d_A, *d_B, *d_C;
    CUDA_CHECK(cudaMalloc(&d_A, sizeof(A)));
    CUDA_CHECK(cudaMalloc(&d_B, sizeof(B)));
    CUDA_CHECK(cudaMalloc(&d_C, sizeof(C)));

    CUDA_CHECK(cudaMemcpy(d_A, A, sizeof(A), cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(d_B, B, sizeof(B), cudaMemcpyHostToDevice));

    dim3 block(16, 16);
    dim3 grid((N + block.x - 1) / block.x,
              (M + block.y - 1) / block.y);

    matmul<<<grid, block>>>(d_A, d_B, d_C, M, N, K);
    CUDA_CHECK(cudaGetLastError());
    CUDA_CHECK(cudaMemcpy(C, d_C, sizeof(C), cudaMemcpyDeviceToHost));

    for (int row = 0; row < M; ++row) {
        for (int col = 0; col < N; ++col) {
            std::printf("%6.1f", C[row * N + col]);
        }
        std::printf("\n");
    }

    CUDA_CHECK(cudaFree(d_A));
    CUDA_CHECK(cudaFree(d_B));
    CUDA_CHECK(cudaFree(d_C));
    return 0;
}