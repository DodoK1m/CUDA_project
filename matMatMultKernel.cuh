// matMatMultKernel.cuh
#ifndef MAT_MAT_MULT_KERNEL_H
#define MAT_MAT_MULT_KERNEL_H

// CUDA kernel function for matrix-matrix multiplication
__global__ void matMatMultKernel(float* Frac, float* conv_mat, float* Cart, int width, int height);

#endif // MAT_MAT_MULT_KERNEL_H
