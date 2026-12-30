#include <cstdio>
#include <cuda_runtime.h>
#include "helper.cu"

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
    float *A, *B, *C;
    CUDA_CHECK(cudaMallocManaged(&A, M * K * sizeof(float)));
    CUDA_CHECK(cudaMallocManaged(&B, K * N * sizeof(float)));
    CUDA_CHECK(cudaMallocManaged(&C, M * N * sizeof(float)));

    for (int i = 0; i < M * K; ++i) {
        A[i] = static_cast<float>(i + 1);
    }
    for (int i = 0; i < K * N; ++i) {
        B[i] = static_cast<float>(i + 7);
    }

    dim3 block(16, 16);
    dim3 grid((N + block.x - 1) / block.x,
              (M + block.y - 1) / block.y);

    matmul<<<grid, block>>>(A, B, C, M, N, K);
    CUDA_CHECK(cudaGetLastError());
    // Wait for the GPU to finish writing C before reading it on the CPU.
    CUDA_CHECK(cudaDeviceSynchronize());

    for (int row = 0; row < M; ++row) {
        for (int col = 0; col < N; ++col) {
            std::printf("%6.1f", C[row * N + col]);
        }
        std::printf("\n");
    }

    CUDA_CHECK(cudaFree(A));
    CUDA_CHECK(cudaFree(B));
    CUDA_CHECK(cudaFree(C));
    return 0;
}
