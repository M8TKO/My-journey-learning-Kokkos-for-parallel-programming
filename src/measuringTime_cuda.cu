#include <iostream>
#include <vector>
#include <chrono>
#include <cuda_runtime.h>

using HiClock = std::chrono::high_resolution_clock;

__global__
void saxpy_kernel(double* x, double* y, double a, std::size_t N) {
    std::size_t i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < N) {
        y[i] = a * x[i] + y[i];
    }
}

static double seconds_since(const HiClock::time_point& t0) {
    return std::chrono::duration<double>(HiClock::now() - t0).count();
}

int main(int argc, char** argv) {
    const std::size_t N = (argc > 1 ? std::stoull(argv[1]) : 50'000'000ULL);
    const int R = (argc > 2 ? std::stoi(argv[2]) : 5);
    const double a = 2.0;

    std::vector<double> h_x(N, 1.0), h_y(N, 0.0);
    double *d_x, *d_y;
    cudaMalloc(&d_x, N * sizeof(double));
    cudaMalloc(&d_y, N * sizeof(double));
    cudaMemcpy(d_x, h_x.data(), N * sizeof(double), cudaMemcpyHostToDevice);
    cudaMemcpy(d_y, h_y.data(), N * sizeof(double), cudaMemcpyHostToDevice);

    dim3 block(256);
    dim3 grid((N + block.x - 1) / block.x);

    // cold timing
    const auto t_total0 = HiClock::now();
    saxpy_kernel<<<grid, block>>>(d_x, d_y, a, N);
    cudaDeviceSynchronize();
    const double total_cold = seconds_since(t_total0);

    // warm timing
    const auto t_warm0 = HiClock::now();
    for (int r = 1; r < R; ++r) {
        saxpy_kernel<<<grid, block>>>(d_x, d_y, a, N);
    }
    cudaDeviceSynchronize();
    const double compute_warm = seconds_since(t_warm0);

    cudaMemcpy(h_y.data(), d_y, N * sizeof(double), cudaMemcpyDeviceToHost);

    double sum = 0.0;
    for (double v : h_y) sum += v;

    std::cout << "[CUDA] N=" << N << " R=" << R
              << " total(cold)=" << total_cold
              << " s, compute(warm)=" << compute_warm
              << " s, checksum=" << sum << "\n";

    cudaFree(d_x);
    cudaFree(d_y);
    return 0;
}
