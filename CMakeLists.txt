cmake_minimum_required(VERSION 3.18 FATAL_ERROR)
project(FlashAttention LANGUAGES CXX CUDA)

# ------------------------------------------------------
# 🧠 基本设置
# ------------------------------------------------------
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# 使用 ccache 加速编译（可选）
find_program(CCACHE_PROGRAM ccache)
if (CCACHE_PROGRAM)
    message(STATUS "✅ ccache found: ${CCACHE_PROGRAM}")
    set(CMAKE_CXX_COMPILER_LAUNCHER ${CCACHE_PROGRAM})
    set(CMAKE_CUDA_COMPILER_LAUNCHER ${CCACHE_PROGRAM})
endif()

# ------------------------------------------------------
# 🔧 构建类型配置（重点）
# ------------------------------------------------------
# 默认改成 Debug，方便 cuda-gdb 调试
if (NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Debug CACHE STRING "Choose build type" FORCE)
endif()

message(STATUS "🧱 Build type: ${CMAKE_BUILD_TYPE}")

# ------------------------------------------------------
# ⚙️ LibTorch 配置
# ------------------------------------------------------
set(TORCH_PATH "${CMAKE_SOURCE_DIR}/libtorch")
set(CMAKE_PREFIX_PATH "${TORCH_PATH}")
find_package(Torch REQUIRED)

# ------------------------------------------------------
# 🚀 CUDA 调试与优化配置
# ------------------------------------------------------

# 自动检测 GPU 架构（可手动改成 86 / 89 / 90）
if (NOT DEFINED CMAKE_CUDA_ARCHITECTURES)
    set(CMAKE_CUDA_ARCHITECTURES 86)
endif()

# 通用 CUDA 编译标志
set(CMAKE_CUDA_FLAGS "${CMAKE_CUDA_FLAGS} --expt-relaxed-constexpr -Xcompiler -fPIC")

# Debug 模式：主机 + 设备端符号完整
set(CMAKE_CUDA_FLAGS_DEBUG "-g -G -O0 -lineinfo")

# RelWithDebInfo 模式：保留行号但开启优化
set(CMAKE_CUDA_FLAGS_RELWITHDEBINFO "-g -O2 -lineinfo")

# Release 模式：只保留行号，不含符号
set(CMAKE_CUDA_FLAGS_RELEASE "-O3 -lineinfo")

# 使用更快的 lld 链接器（可选）
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -fuse-ld=lld -Wl,--as-needed")

# ------------------------------------------------------
# 📦 源文件与可执行文件
# ------------------------------------------------------
add_executable(flash-atten-main
    flash-atten-main.cu
    flash.cu
)

# 链接 Torch 库
target_link_libraries(flash-atten-main "${TORCH_LIBRARIES}")
set_property(TARGET flash-atten-main PROPERTY CXX_STANDARD 17)

# ------------------------------------------------------
# 🧩 RPATH 修复：运行时找到 libtorch.so
# ------------------------------------------------------
set_target_properties(flash-atten-main PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}"
    BUILD_RPATH "${TORCH_PATH}/lib"
)

# ------------------------------------------------------
# 🧩 启用 CUDA 调试符号同步
# ------------------------------------------------------
# 确保 NVCC 不会剥离 GPU 符号
set_target_properties(flash-atten-main PROPERTIES
    CUDA_SEPARABLE_COMPILATION ON
    POSITION_INDEPENDENT_CODE ON
)

# ------------------------------------------------------
# ✅ 打印调试信息
# ------------------------------------------------------
message(STATUS "Torch include dir: ${TORCH_INCLUDE_DIRS}")
message(STATUS "Torch lib dir: ${TORCH_PATH}/lib")
message(STATUS "CUDA architectures: ${CMAKE_CUDA_ARCHITECTURES}")
message(STATUS "CUDA Flags (Debug): ${CMAKE_CUDA_FLAGS_DEBUG}")
