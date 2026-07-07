cmake_minimum_required(VERSION 3.22)

project(MvCoreTest LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 COMPONENTS Core Widgets REQUIRED)
find_package(ManiVault COMPONENTS Core PointData CONFIG REQUIRED)

add_library(MvCoreTestLib SHARED mv_core_test.cpp)

target_include_directories(MvCoreTestLib PRIVATE "${ManiVault_INCLUDE_DIR}")

target_link_libraries(MvCoreTestLib PRIVATE
    Qt6::Core
    Qt6::Widgets
    ManiVault::Core
    ManiVault::PointData
)

target_compile_features(MvCoreTestLib PRIVATE cxx_std_20)
