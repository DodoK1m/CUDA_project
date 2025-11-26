#include "read_cif.h"
#include <iostream>
#include <sstream>
#include <fstream>
#include <string>
#include <vector>
#include <tuple>

std::tuple<std::vector<float>, std::vector<std::string>, std::vector<float>, std::vector<float>> read_cif(const std::string& filename, const std::string& targetLine, const std::string& len_tag, const std::string& angle_tag)
{
    std::ifstream file(filename);
    std::string line;
    std::vector<std::string> atoms;
    int lat_num = 0;
    int ang_num = 0;
    std::vector<float> atoms_position;
    std::vector<float> lat_vec;
    std::vector<float> ang_vec;
    bool start_atom_postion = false;


    if (file.is_open()) {
        while (std::getline(file, line)) {
            size_t lat = line.find(len_tag);
            size_t ang = line.find(angle_tag);
            
            if (lat != std::string::npos) {
                std::istringstream iss(line);
                std::string token;
                int currentPosition = 0;

                while (iss >> token) {
                    if (currentPosition == 1) {
                    lat_vec.push_back(std::stof(token));
                    }
                    currentPosition++;   
                }
            }

            if (ang != std::string::npos) {
                std::istringstream iss(line);
                std::string token;
                int currentPosition = 0;

                while (iss >> token) {
                    if (currentPosition == 1) {
                    ang_vec.push_back(std::stof(token));
                    }
                    currentPosition++;   
                }
            }

            // Check if the target line is reached
            if (line == targetLine) {
                start_atom_postion = true;
                continue; // Skip the target line itself
            }

            // Start processing subsequent lines
            if (start_atom_postion) {
                // Process the line (e.g., print it)
                std::istringstream iss(line);
                std::string token;
                int currentPosition = 0;
                
                while (iss >> token) {
                    if (currentPosition == 1) {
                        atoms.push_back(token);
                    }
                    if (currentPosition >= 3 && currentPosition < 6 ) {
                        atoms_position.push_back(std::stof(token));

                    }
                    currentPosition++;
                }
                    
            }
        }
        file.close();
    } else {
        std::cerr << "Unable to open file: " << filename << std::endl;
    }
    
    size_t numRows = atoms_position.size() / 3;
    
    std::vector<std::vector<float>> atoms_matrix(numRows);

    for (size_t i = 0; i < numRows; ++i) {
        for (size_t j = 0; j < 3; ++j) {
            atoms_matrix[i].push_back(atoms_position[i * 3 + j]);
        }
    }



    return std::make_tuple(atoms_position, atoms, lat_vec, ang_vec);
}

