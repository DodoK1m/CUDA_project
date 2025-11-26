#include <cmath>
#include <cuda_runtime.h>
#include <typeinfo>
#include <iostream>
#include <chrono>
#include "read_cif.h"
#include "FracToCart.h"
#include "matMatMultKernel.cuh"
#include "calculate_distances.cuh"


int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s <.cif file name>\n", argv[0]);
        return 1;
    }

    //Read file
    //std::string filename = "/home/doyeon/Desktop/Classes/Fall_2023/CS_759/Final_project/Si18O29.cif"; // Replace with your file path
    std::string filename = argv[1];
    //std::string filename = "Si18O29.cif";
    std::string targetLine = " _atom_site_occupancy"; // Replace with the line to start after
    std::string len_tag =  "_cell_length";
    std::string angle_tag = "_cell_angle";

    // Measure the time taken by the convolve function
    auto start = std::chrono::high_resolution_clock::now();

    auto [atoms_position, atoms, lat_vec, ang_vec] = read_cif(filename, targetLine, len_tag, angle_tag);

    std::vector<float> conv_mat = FracToCart(lat_vec, ang_vec);
    auto end = std::chrono::high_resolution_clock::now();
    auto duration = std::chrono::duration_cast<std::chrono::microseconds>(end - start);




    //for (const std::string& word : atoms) {
    //    std::cout << word << " ";
    //}
    //std::cout << std::endl;

    

    //for (float mat : conv_mat) {
    //    std::cout << mat << " ";
    //}
    //std::cout << std::endl;

    
    size_t numRows = atoms_position.size() / 3;
    size_t size = atoms_position.size()*sizeof(float);

    const int width = 3; // Width of the matrices
    const int height = numRows; // Height of the matrices
    // float h_Frac[height * 3] = { /* Initialize matrix A */ };
    float h_Cart[height * 3]; // Result matrix

    float *d_Frac, *d_conv_mat, *d_Cart;
    cudaMalloc(&d_Frac, size);
    cudaMalloc(&d_conv_mat, 3 * 3 * sizeof(float));
    cudaMalloc(&d_Cart, size);

    cudaMemcpy(d_Frac, atoms_position.data(), size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_conv_mat, conv_mat.data(), 3 * 3 * sizeof(float), cudaMemcpyHostToDevice);

    // Create CUDA events for timing
    cudaEvent_t start_gpu, stop_gpu;
    cudaEventCreate(&start_gpu);
    cudaEventCreate(&stop_gpu);

    // Start timing
    cudaEventRecord(start_gpu);


    dim3 blockSize(16, 16);
    dim3 numBlocks((width + blockSize.x - 1) / blockSize.x, 
                   (height + blockSize.y - 1) / blockSize.y);
    matMatMultKernel<<<numBlocks, blockSize>>>(d_Frac, d_conv_mat, d_Cart, width, height);

    cudaMemcpy(h_Cart, d_Cart, size, cudaMemcpyDeviceToHost);

    cudaFree(d_Frac);
    cudaFree(d_conv_mat);
    //cudaFree(d_Cart);

    float *d_output, *d_Cart_mat;
    cudaMalloc(&d_output, height * height * sizeof(float));
    float h_output[height*height];
    float threshold = 5.0;

    cudaMalloc(&d_Cart_mat, height * 3 * sizeof(float));
    cudaMemcpy(d_Cart_mat, h_Cart, height * 3 * sizeof(float), cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (height + threadsPerBlock - 1) / threadsPerBlock;
    calculate_distances<<<blocksPerGrid, threadsPerBlock>>>(d_Cart, d_output, height);
    
    // Stop timing
    cudaEventRecord(stop_gpu);
    cudaEventSynchronize(stop_gpu);

    

    // Copy result back to host
    cudaMemcpy(h_output, d_output, height * height * sizeof(float), cudaMemcpyDeviceToHost);

    // Print the results
    for (int i = 0; i < height; ++i) {
        for (int j = i + 1; j < height; ++j) {
            float distance = h_output[i * height + j];
            if (distance <= threshold) {
                std::cout << "Distance between points " << i << " and " << j << ": " << distance << std::endl;
            }
        }
    }

    // Calculate elapsed time
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start_gpu, stop_gpu);

    printf("%f ms\n", milliseconds);

    // Print the time taken in milliseconds
    std::cout << "Time taken by convolve function: " << duration.count()*0.001 << " milliseconds" << std::endl;

    //for (int i = 0; i < height; ++i) {
    //    for (int j = 0; j < width; ++j) {
    //        std::cout << "matC[" << i << "][" << j << "] = " << h_Cart[i * width + j] << " ";
    //    }
    //    std::cout << std::endl;
    //}

    cudaFree(d_output);
    cudaFree(d_Cart);
    //cudaFree(d_Cart_mat);

    return 0;
}


