cmake_minimum_required(VERSION 3.24)
project(LearningKokkos LANGUAGES CXX CUDA)  # <-- add CUDA here

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Tell CMake where to find the installed Kokkos
set(CMAKE_PREFIX_PATH "$ENV{HOME}/kokkos-install" ${CMAKE_PREFIX_PATH})

find_package(Kokkos REQUIRED)

add_executable(fold_expression src/fold_expression.cpp)

add_executable(measuringTime_openmp src/measuringTime_openmp.cpp)

add_executable(measuringTime_cuda src/measuringTime_cuda.cu)
set_target_properties(measuringTime_cuda PROPERTIES
    CUDA_SEPARABLE_COMPILATION ON
)

add_executable(measuringTime_kokkos src/measuringTime_kokkos.cpp)
target_link_libraries(measuringTime_kokkos PRIVATE Kokkos::kokkos)
