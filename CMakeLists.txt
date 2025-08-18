cmake_minimum_required(VERSION 3.24)
project(LearningKokkos LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
cmake_policy(SET CMP0077 NEW)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

set(CPM_DOWNLOAD_LOCATION "${CMAKE_BINARY_DIR}/cmake/CPM.cmake")
if(NOT EXISTS "${CPM_DOWNLOAD_LOCATION}")
  file(DOWNLOAD
    "https://github.com/cpm-cmake/CPM.cmake/releases/latest/download/CPM.cmake"
    "${CPM_DOWNLOAD_LOCATION}"
    TLS_VERIFY ON
  )
endif()
include("${CPM_DOWNLOAD_LOCATION}")

CPMAddPackage("gh:kokkos/kokkos#4.4.00")

add_executable(fold_expression src/fold_expression.cpp)
add_executable(measuringTimeWithKokkos src/measuringTimeWithKokkos.cpp)

target_link_libraries(measuringTimeWithKokkos PRIVATE Kokkos::kokkos)