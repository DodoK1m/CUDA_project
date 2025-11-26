// calculate_distances.cuh
#ifndef CALCULATE_DISTANCES_H
#define CALCULATE_DISTANCES_H

// CUDA kernel declaration for calculating distances
__global__ void calculate_distances(float *pos, float *output, int height);

#endif // CALCULATE_DISTANCES_H
