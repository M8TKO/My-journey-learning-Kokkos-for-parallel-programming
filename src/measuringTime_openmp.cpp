#include <iostream>
#include <vector>
#include <chrono>
#include <omp.h>

using HiClock = std::chrono::high_resolution_clock;

static double seconds_since(const HiClock::time_point& t0) {
    return std::chrono::duration<double>(HiClock::now() - t0).count();
}

static double checksum(const std::vector<double>& v) {
    double s = 0.0;
    for (double x : v) s += x;
    return s;
}

int main(int argc, char** argv) {
    const std::size_t N = (argc > 1 ? std::stoull(argv[1]) : 50'000'000ULL);
    const int R = (argc > 2 ? std::stoi(argv[2]) : 5);
    const double a = 2.0;

    std::vector<double> x(N, 1.0), y(N, 0.0);

    // cold timing
    const auto t_total0 = HiClock::now();
#pragma omp parallel for schedule(static)
    for (std::ptrdiff_t i = 0; i < (std::ptrdiff_t)N; ++i) {
        y[i] = a * x[i] + y[i];
    }
    const double total_cold = seconds_since(t_total0);

    // warm timing
    const auto t_warm0 = HiClock::now();
    for (int r = 1; r < R; ++r) {
#pragma omp parallel for schedule(static)
        for (std::ptrdiff_t i = 0; i < (std::ptrdiff_t)N; ++i) {
            y[i] = a * x[i] + y[i];
        }
    }
    const double compute_warm = seconds_since(t_warm0);

    std::cout << "[OpenMP] N=" << N << " R=" << R
              << " total(cold)=" << total_cold
              << " s, compute(warm)=" << compute_warm
              << " s, checksum=" << checksum(y) << "\n";
    return 0;
}
