#include <iostream>
#include <chrono>
#include <Kokkos_Core.hpp>

using HiClock = std::chrono::high_resolution_clock;

static double seconds_since(const HiClock::time_point& t0) {
    return std::chrono::duration<double>(HiClock::now() - t0).count();
}

int main(int argc, char** argv) {
    const std::size_t N = (argc > 1 ? std::stoull(argv[1]) : 50'000'000ULL);
    const int R = (argc > 2 ? std::stoi(argv[2]) : 5);
    const double a = 2.0;

    double kokkos_total_sec = 0.0;
    double kokkos_compute_sec = 0.0;
    double sum_kokkos = 0.0;

    {
        const auto t_total0 = HiClock::now();
        Kokkos::initialize(argc, argv);
        {

            Kokkos::View<double*> x("x", N);
            Kokkos::View<double*> y("y", N);

            Kokkos::parallel_for("init", N, KOKKOS_LAMBDA(std::size_t i) {
                x(i) = 1.0;
                y(i) = 0.0;
            });
            Kokkos::fence();

            Kokkos::Timer ktimer;
            for (int r = 0; r < R; ++r) {
                Kokkos::parallel_for("saxpy", N, KOKKOS_LAMBDA(std::size_t i) {
                    y(i) = a * x(i) + y(i);
                });
            }
            Kokkos::fence();
            kokkos_compute_sec = ktimer.seconds();

            auto y_h = Kokkos::create_mirror_view_and_copy(Kokkos::HostSpace(), y);
            for (std::size_t i = 0; i < N; ++i) sum_kokkos += y_h(i);
        }
        Kokkos::finalize();
        kokkos_total_sec = seconds_since(t_total0);
    }

    std::cout << "[Kokkos] N=" << N << " R=" << R
              << " total(cold)=" << kokkos_total_sec
              << " s, compute(warm)=" << kokkos_compute_sec
              << " s, checksum=" << sum_kokkos << "\n";

    return 0;
}
