cmake_minimum_required(VERSION 3.16)
project(app C)
include(CheckCSourceCompiles)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

if(NOT MSVC)
  add_compile_options(-Wall -Wextra -Wconversion -Wshadow -Werror)
endif()

# Bad addresses and undefined behaviour stop the tests. Some systems do not have the libraries for it: then it is off.
option(SANITIZE "Check addresses and undefined behaviour" OFF)
if(SANITIZE)
  set(sanitizers -fsanitize=address,undefined -fno-sanitize-recover=all)
  string(REPLACE ";" " " CMAKE_REQUIRED_FLAGS "${sanitizers}")
  check_c_source_compiles("int main(void) { return 0; }" HAS_SANITIZERS)
  unset(CMAKE_REQUIRED_FLAGS)
  if(HAS_SANITIZERS)
    add_compile_options(${sanitizers})
    add_link_options(${sanitizers})
  endif()
endif()

file(GLOB core_sources CONFIGURE_DEPENDS src/core/*.c)
add_library(core ${core_sources})
target_include_directories(core PUBLIC src)

# The target has a fixed name: a project called test or core would clash with one of CMake's or ours.
add_executable(program src/main.c)
set_target_properties(program PROPERTIES OUTPUT_NAME @SLUG@)
target_link_libraries(program PRIVATE core)

enable_testing()
file(GLOB test_sources CONFIGURE_DEPENDS tests/test_*.c)
foreach(test_source ${test_sources})
  get_filename_component(test_name ${test_source} NAME_WE)
  add_executable(${test_name} ${test_source})
  target_link_libraries(${test_name} PRIVATE core)
  add_test(NAME ${test_name} COMMAND ${test_name})
endforeach()
