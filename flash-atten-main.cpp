#include <torch/torch.h>

#include <iostream>

int main() {
    const int batch_size = 16;
    const int n_head = 12;
    const int seq_len = 64;
    const int head_embd = 64;
    torch::Tensor tensor = torch::rand({2, 3});
    std::cout << tensor << std::endl;

    
    return 0;
}
