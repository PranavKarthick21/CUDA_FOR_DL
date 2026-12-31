#ifndef  Helper.HPP 
#define Helper.HPP
__global__ void ReLU(const float* vector, int m, int n, float* output);
__global__ void convLayer(const float* A, const float* filter, float* output , int row_A,int col_A, int row_filter, int col_filter,int output_rows, int output_cols);
__global__ void matmul(const float* A, const float* B, float* C, int M, int N, int K); 
#endif