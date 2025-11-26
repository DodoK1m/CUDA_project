#include <iostream>
#include <cmath>
#include <cuda.h>
#include <cuda_runtime.h>

// CUDA Kernel for calculating distances
__global__ void calculate_distances(const float *x, const float *y, const float *z, float *output, int n) {
    int index = blockIdx.x * blockDim.x + threadIdx.x;
    int stride = blockDim.x * gridDim.x;

    for (int i = index; i < n; i += stride) {
        for (int j = i + 1; j < n; j++) {
            float dx = x[i] - x[j];
            float dy = y[i] - y[j];
            float dz = z[i] - z[j];
            output[i * n + j] = sqrtf(dx * dx + dy * dy + dz * dz);
        }
    }
}

int main() {
    const int n = 20;
    float threshold = 5.0;
    float h_x[n], h_y[n],h_z [n], h_output[n*n];

    // Initialize host arrays with sample data
    for (int i = 0; i < n; ++i) {
        h_x[i] = static_cast<float>(rand()) / RAND_MAX* 5 - 2.5;
        h_y[i] = static_cast<float>(rand()) / RAND_MAX* 5 - 2.5;
        h_z[i] = static_cast<float>(rand()) / RAND_MAX* 5 - 2.5;
    }

    float *d_x, *d_y, *d_z, *d_output;

    // Allocate device memory
    cudaMalloc((void **)&d_x, n * sizeof(float));
    cudaMalloc((void **)&d_y, n * sizeof(float));
    cudaMalloc((void **)&d_z, n * sizeof(float));
    cudaMalloc((void **)&d_output, n * n * sizeof(float));

    // Copy data from host to device
    cudaMemcpy(d_x, h_x, n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(d_y, h_y, n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(d_z, h_z, n * sizeof(float), cudaMemcpyHostToDevice);

    // Create CUDA events for timing
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    // Start timing
    cudaEventRecord(start);

    // Launch the kernel
    int threadsPerBlock = 256;
    int blocksPerGrid = (n + threadsPerBlock - 1) / threadsPerBlock;
    calculate_distances<<<blocksPerGrid, threadsPerBlock>>>(d_x, d_y, d_z, d_output, n);

    // Stop timing
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    // Calculate elapsed time
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);

    // Copy result back to host
    cudaMemcpy(h_output, d_output, n * n * sizeof(float), cudaMemcpyDeviceToHost);

    printf("%f ms\n", milliseconds);

    // Print the results
    for (int i = 0; i < n; ++i) {
        for (int j = i + 1; j < n; ++j) {
            float distance = h_output[i * n + j];
            if (distance <= threshold) {
                std::cout << "Distance between points " << i << " and " << j << ": " << distance << std::endl;
            }
        }
    }

    // Free device memory
    cudaFree(d_x);
    cudaFree(d_y);
    cudaFree(d_z);
    cudaFree(d_output);

    return 0;
}
