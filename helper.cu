__global__ void matmul(const float* A, const float* B, float* C,
                       int M, int N, int K) {
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;

    if (row >= M || col >= N) return;

    float sum = 0.0f;
    for (int k = 0; k < K; ++k) {
        sum+=A[row*K+k]*B[k*N+col];
    }


    C[row * N + col] = sum;
}

__global__ void convLayer(const float* A, const float* filter, float* output , int row_A,int col_A, int row_filter, int col_filter,int output_rows, int output_cols){
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    if (row>=output_rows|| col>=output_cols)return ;
    float sum = 0;
    for(int r=0;r<row_filter;r++){
        for(int c=0; c<col_filter ; c++){
            sum+=filter[r*col_filter+c]*A[row*col_A + col + r*col_A+ c];
        }
    }
    output[output_cols*row+col]=sum;


}
__global__ void ReLU(const float* vector,const int m, const int n, float* output){
    int col = threadIdx.x + blockIdx.x * blockDim.x;
    int row = threadIdx.y + blockIdx.y*blockDim.y;
    if(row>=m || col>=n)return;
    output[row*n + col]=vector[row*n+col]>0?vector[row*n+col]:0;

}
