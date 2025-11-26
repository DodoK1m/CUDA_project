#include "FracToCart.h"
#include <cmath>
#include <iostream>
#include <vector>


inline float degreesToRadians(float degrees) {
    return degrees * static_cast<float>(M_PI) / 180.0f;
}


std::vector<float> FracToCart(const std::vector<float>& lat_vec, const std::vector<float>& angles) {
    // Convert angles to radians
    float radX = degreesToRadians(angles[0]);
    float radY = degreesToRadians(angles[1]);
    float radZ = degreesToRadians(angles[2]);

    // Calculate direction vector (this is a simple example and might vary based on your application)
    std::vector<float> conv_mat(9);
    float n2 = (cos(radX) -cos(radY)*cos(radZ))/sin(radZ);
    
    conv_mat[0] = lat_vec[0]; // X component
    conv_mat[1] = 0;
    conv_mat[2] = 0;

    conv_mat[3] = lat_vec[1] * cos(radZ);
    conv_mat[4] = lat_vec[1] * sin(radZ);
    conv_mat[5] = 0;

    conv_mat[6] = lat_vec[2] * cos(radY);
    conv_mat[7] = lat_vec[2] *n2;
    conv_mat[8] = lat_vec[2]*sqrtf(sin(radY) * sin(radY) - n2*n2);

    return conv_mat;
}

