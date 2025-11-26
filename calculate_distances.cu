// CUDA Kernel for calculating distances
__global__ void calculate_distances(float *pos, float *output, int height) {
    int index = blockIdx.x * blockDim.x + threadIdx.x;
    int stride = blockDim.x * gridDim.x;

    for (int i = index; i < height; i += stride) {
        for (int j = i + 1; j < height; j++) {
            float dx = pos[i*3] - pos[j*3];
            float dy = pos[i*3+1] - pos[j*3+1];
            float dz = pos[i*3+2] - pos[j*3+2];
            output[i * height + j] = sqrtf(dx * dx + dy * dy + dz * dz);
        }
    }
}