__global__ void matMatMultKernel(float* Frac, float* conv_mat, float* Cart, int width, int height) {
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;

    if (row < height && col < width) {
        float sum = 0.0f;
        for (int i = 0; i < width; ++i) {
            sum += Frac[row * width + i] * conv_mat[i * width + col];
        }
        Cart[row * width + col] = sum;
    }
}