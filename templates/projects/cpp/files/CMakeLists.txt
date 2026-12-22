cmake_minimum_required(VERSION 3.16)
project(app CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(NOT MSVC)
  add_compile_options(-Wall -Wextra -Werror)
endif()

file(GLOB core_sources CONFIGURE_DEPENDS src/core/*.cpp)
add_library(core ${core_sources})
target_include_directories(core PUBLIC src)

# The target has a fixed name: a project called test or core would clash with one of CMake's or ours.
add_executable(program src/main.cpp)
set_target_properties(program PROPERTIES OUTPUT_NAME @SLUG@)
target_link_libraries(program PRIVATE core)

enable_testing()
file(GLOB test_sources CONFIGURE_DEPENDS tests/test_*.cpp)
foreach(test_source ${test_sources})
  get_filename_component(test_name ${test_source} NAME_WE)
  add_executable(${test_name} ${test_source})
  target_link_libraries(${test_name} PRIVATE core)
  add_test(NAME ${test_name} COMMAND ${test_name})
endforeach()
