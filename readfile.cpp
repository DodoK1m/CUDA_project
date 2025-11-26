#include <iostream>
#include <fstream>
#include <sstream>
#include <vector>
#include <string>

std::vector<std::vector<int>> readFileToVector(const std::string& filename) {
    std::ifstream file(filename);
    std::vector<std::vector<int>> data;
    std::string line;

    if (file.is_open()) {
        while (std::getline(file, line)) {
            std::istringstream iss(line);
            std::vector<int> lineData;
            int num;

            while (iss >> num) {
                lineData.push_back(num);
            }

            data.push_back(lineData);
        }
        file.close();
    } else {
        std::cerr << "Unable to open file: " << filename << std::endl;
    }

    return data;
}


int main() {
    std::string filename = "/home/doyeon/Desktop/Classes/Fall_2023/CS_759/Final_project/Si18O29.cif";
    std::vector<std::vector<int>> fileData = readFileToVector(filename);

    // Example: Print the data
    for (const auto& line : fileData) {
        for (int num : line) {
            std::cout << num << ' ';
        }
        std::cout << std::endl;
    }

    return 0;
}
