// read_cif.h
#ifndef READ_CIF_H
#define READ_CIF_H

#include <string>
#include <vector>
#include <tuple>

std::tuple<std::vector<float>, std::vector<std::string>, std::vector<float>, std::vector<float>> 
read_cif(const std::string& filename, const std::string& targetLine, const std::string& len_tag, const std::string& angle_tag);

#endif // READ_CIF_H
