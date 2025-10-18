#!/bin/bash
set -e  # 出错就立即退出

# =============================
# ⚙️  项目信息配置
# =============================
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BUILD_DIR="$PROJECT_DIR/build"
LIBTORCH_DIR="$PROJECT_DIR/libtorch"
CMAKE_BUILD_TYPE=Debug

echo "=============================="
echo "🚀 FlashAttention Build Script"
echo "=============================="
echo "Project Dir: $PROJECT_DIR"
echo "Build Dir:   $BUILD_DIR"
echo "LibTorch:    $LIBTORCH_DIR"
echo "Build Type:  $CMAKE_BUILD_TYPE"
echo

# =============================
# 🧹 Step 1. 清理旧构建（可选）
# =============================
if [ "$1" == "clean" ]; then
    echo "🧹 Cleaning build directory..."
    rm -rf "$BUILD_DIR"
    echo "✅ Clean complete!"
    exit 0
fi

# =============================
# 🏗️ Step 2. 创建 build 目录
# =============================
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# =============================
# 🧠 Step 3. 配置 CMake
# =============================
echo "🔧 Configuring CMake..."
cmake -DCMAKE_BUILD_TYPE=$CMAKE_BUILD_TYPE -DCMAKE_PREFIX_PATH="$LIBTORCH_DIR" ..

# =============================
# ⚙️ Step 4. 编译项目
# =============================
echo
echo "🛠️  Building project..."
cmake --build . --config $CMAKE_BUILD_TYPE -j$(nproc)

# =============================
# ✅ Step 5. 检查可执行文件
# =============================
EXE="$BUILD_DIR/flash-atten-main"
if [ -f "$EXE" ]; then
    echo
    echo "✅ Build successful!"
    echo "Executable: $EXE"
else
    echo
    echo "❌ Build failed! Executable not found."
    exit 1
fi

# =============================
# 🚀 Step 6. 可选：运行程序
# =============================
if [ "$1" == "run" ]; then
    echo
    echo "▶️  Running program..."
    export LD_LIBRARY_PATH="$LIBTORCH_DIR/lib:/usr/local/cuda/lib64:$LD_LIBRARY_PATH"
    "$EXE"
fi

echo
echo "🎉 Done!"
