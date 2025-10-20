#include <algorithm>
#include <cmath>
#include <iostream>
#include <limits>
#include <type_traits>
#include <vector>

namespace MathOps {

// -------------------------------
// Softmax 模板类
// -------------------------------
template <typename T> class Softmax {
    static_assert(std::is_floating_point<T>::value, "Softmax only supports floating point types");

  public:
    // ---------------------------
    // 朴素实现（数值不稳定）
    // ---------------------------
    static std::vector<T> Naive(const std::vector<T>& src) {
        std::vector<T> dst(src.size());
        T sum = 0;

        for (T x : src)
            sum += std::exp(x);

        for (size_t i = 0; i < src.size(); ++i)
            dst[i] = std::exp(src[i]) / sum;

        return dst;
    }

    // ---------------------------
    // 稳定实现（减去最大值）
    // ---------------------------
    static std::vector<T> Stable(const std::vector<T>& src) {
        std::vector<T> dst(src.size());

        T max_val = -std::numeric_limits<T>::infinity();
        for (T x : src)
            if (x > max_val)
                max_val = x;

        T sum = 0;
        for (T x : src)
            sum += std::exp(x - max_val);

        for (size_t i = 0; i < src.size(); ++i)
            dst[i] = std::exp(src[i] - max_val) / sum;

        return dst;
    }

    // ---------------------------
    // 在线算法（更稳定）
    // ---------------------------
    static std::vector<T> Online(const std::vector<T>& src) {
        const size_t n = src.size();
        std::vector<T> dst(n);

        T m = -std::numeric_limits<T>::infinity();
        T s = 0;

        for (T x : src) {
            T m_new = std::max(m, x);
            s = s * std::exp(m - m_new) + std::exp(x - m_new);
            m = m_new;
        }

        for (size_t i = 0; i < n; ++i)
            dst[i] = std::exp(src[i] - m) / s;

        return dst;
    }

    // ---------------------------
    // 调试输出（可选）
    // ---------------------------
    static void Print(const std::vector<T>& vec, const std::string& name = "") {
        if (!name.empty())
            std::cout << name << ": ";
        for (T v : vec)
            std::cout << v << " ";
        std::cout << "\n";
    }
};

} // namespace MathOps

int main() {
    using T = double; // 可以改为 float / long double

    std::vector<T> input = {1.0, 2.0, 3.0, 4.5};

    auto naive = MathOps::Softmax<T>::Naive(input);
    auto stable = MathOps::Softmax<T>::Stable(input);
    auto online = MathOps::Softmax<T>::Online(input);

    MathOps::Softmax<T>::Print(input, "输入");
    MathOps::Softmax<T>::Print(naive, "Naive Softmax");
    MathOps::Softmax<T>::Print(stable, "Stable Softmax");
    MathOps::Softmax<T>::Print(online, "Online Softmax");

    return 0;
}
