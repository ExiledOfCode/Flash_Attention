cmake_minimum_required(VERSION 3.18 FATAL_ERROR)
project(FlashAttentionExample LANGUAGES CXX CUDA)

set(CMAKE_CXX_COMPILER_LAUNCHER ccache)
set(CMAKE_CUDA_COMPILER_LAUNCHER ccache)

set(CMAKE_PREFIX_PATH "/workspace/Open_Source_Projects/Flash_Attention/libtorch")
find_package(Torch REQUIRED)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_BUILD_TYPE Debug)

# 关键：开启 CUDA 调试符号
set(CMAKE_CUDA_FLAGS_DEBUG "-G -lineinfo")

add_executable(flash-atten-main flash-atten-main.cpp)
target_link_libraries(flash-atten-main "${TORCH_LIBRARIES}")
