cmake_minimum_required(VERSION 3.18 FATAL_ERROR)
project(FlashAttention LANGUAGES CXX CUDA)

# ------------------------------------------------------
# 🧠 通用设置
# ------------------------------------------------------
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# 使用 ccache 加速编译
find_program(CCACHE_PROGRAM ccache)
if (CCACHE_PROGRAM)
    message(STATUS "ccache found: ${CCACHE_PROGRAM}")
    set(CMAKE_CXX_COMPILER_LAUNCHER ${CCACHE_PROGRAM})
    set(CMAKE_CUDA_COMPILER_LAUNCHER ${CCACHE_PROGRAM})
endif()

# ------------------------------------------------------
# 🔧 构建类型配置
# ------------------------------------------------------
if (NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo CACHE STRING "Choose build type" FORCE)
endif()

message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")

# ------------------------------------------------------
# ⚙️ LibTorch 配置
# ------------------------------------------------------
set(TORCH_PATH "${CMAKE_SOURCE_DIR}/libtorch")
set(CMAKE_PREFIX_PATH "${TORCH_PATH}")
find_package(Torch REQUIRED)

# ------------------------------------------------------
# 🚀 CUDA 调试与优化配置
# ------------------------------------------------------
# 编译架构（自动检测或手动设置）
if (NOT DEFINED CMAKE_CUDA_ARCHITECTURES)
    set(CMAKE_CUDA_ARCHITECTURES 86)
endif()

# 编译标志
set(CMAKE_CUDA_FLAGS "${CMAKE_CUDA_FLAGS} --expt-relaxed-constexpr -Xcompiler -fPIC")

# Debug 模式下增加符号信息
set(CMAKE_CUDA_FLAGS_DEBUG "-G -lineinfo -O0")
set(CMAKE_CUDA_FLAGS_RELWITHDEBINFO "-O2 -lineinfo")

# 使用更快的 lld 链接器（可选）
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -fuse-ld=lld -Wl,--as-needed")

# ------------------------------------------------------
# 📦 源文件与可执行文件
# ------------------------------------------------------
add_executable(flash-atten-main
    flash-atten-main.cu
    flash.cu
)

target_link_libraries(flash-atten-main "${TORCH_LIBRARIES}")
set_property(TARGET flash-atten-main PROPERTY CXX_STANDARD 17)

# ------------------------------------------------------
# 🧩 修复 LibTorch RPATH 问题
# ------------------------------------------------------
# 确保运行时可以找到 libtorch.so
set_target_properties(flash-atten-main PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}"
    BUILD_RPATH "${TORCH_PATH}/lib"
)

# ------------------------------------------------------
# ✅ 打印构建信息
# ------------------------------------------------------
message(STATUS "Torch include dir: ${TORCH_INCLUDE_DIRS}")
message(STATUS "Torch lib dir: ${TORCH_PATH}/lib")
message(STATUS "CUDA architectures: ${CMAKE_CUDA_ARCHITECTURES}")
