#!/bin/bash
# =======================================
# C++ / CUDA 项目批量 clang-format 脚本
# 支持 .cpp / .hpp / .cc / .h / .cu / .cuh
# 自动跳过 .gitignore 和 .gitmodules
# =======================================

# 检查 clang-format 是否存在
if ! command -v clang-format &> /dev/null; then
    echo "❌ 未找到 clang-format，请先安装。"
    echo "   Ubuntu: sudo apt install clang-format"
    echo "   macOS:  brew install clang-format"
    exit 1
fi

# 检查 .clang-format 文件
if [ ! -f ".clang-format" ]; then
    echo "❌ 未找到 .clang-format 文件，请在项目根目录创建一个。"
    exit 1
fi

# 获取 .gitmodules 中的子模块路径
SUBMODULE_PATHS=()
if [ -f ".gitmodules" ]; then
    echo "🔍 读取 .gitmodules 中的子模块路径..."
    while read -r line; do
        if [[ $line == path* ]]; then
            path=$(echo "$line" | awk -F'=' '{print $2}' | xargs)
            SUBMODULE_PATHS+=("$path")
        fi
    done < .gitmodules
fi

# 判断是否是 git 仓库
if git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "🔍 使用 git 跳过 .gitignore 和子模块..."
    FILES=$(git ls-files --cached --others --exclude-standard | grep -E '\.(cpp|cc|cxx|hpp|h|cu|cuh)$')
else
    echo "⚠️ 当前目录不是 git 仓库，使用 find 全局搜索..."
    FILES=$(find . -type f \( \
        -name "*.cpp" -o -name "*.cc" -o -name "*.cxx" -o \
        -name "*.hpp" -o -name "*.h" -o \
        -name "*.cu" -o -name "*.cuh" \
    \))
fi

# 从 FILES 中排除子模块路径
if [ ${#SUBMODULE_PATHS[@]} -gt 0 ]; then
    for SUB in "${SUBMODULE_PATHS[@]}"; do
        FILES=$(echo "$FILES" | grep -v "^$SUB/")
    done
fi

if [ -z "$FILES" ]; then
    echo "⚠️ 没有找到可格式化的源文件。"
    exit 0
fi

echo "🎯 开始格式化..."
for FILE in $FILES; do
    echo "✨ 格式化: $FILE"
    if [[ "$FILE" == *.cu || "$FILE" == *.cuh ]]; then
        clang-format -style=file -assume-filename=.cpp -i "$FILE"
    else
        clang-format -style=file -i "$FILE"
    fi
done

echo "✅ 所有 C++ / CUDA 文件格式化完成！"
