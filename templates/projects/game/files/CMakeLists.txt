cmake_minimum_required(VERSION 3.16)
project(app C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Only for our code: raylib has its own warnings.
if(NOT MSVC)
  set(strict -Wall -Wextra -Werror)
endif()

file(GLOB core_sources CONFIGURE_DEPENDS src/core/*.cpp)
add_library(core ${core_sources})
target_include_directories(core PUBLIC src)
target_compile_options(core PRIVATE ${strict})

# The window. It needs raylib, which is downloaded the first time; the tests need neither.
# The target has a fixed name: a project called test or core would clash with one of CMake's or ours.
option(GAME_WINDOW "Build the game, not only its rules" OFF)
if(GAME_WINDOW)
  include(FetchContent)
  set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
  FetchContent_Declare(raylib GIT_REPOSITORY https://github.com/raysan5/raylib.git GIT_TAG 5.5 GIT_SHALLOW TRUE)
  FetchContent_MakeAvailable(raylib)
  add_executable(program src/main.cpp)
  set_target_properties(program PROPERTIES OUTPUT_NAME @SLUG@)
  target_compile_options(program PRIVATE ${strict})
  target_link_libraries(program PRIVATE core raylib)
endif()

enable_testing()
file(GLOB test_sources CONFIGURE_DEPENDS tests/test_*.cpp)
foreach(test_source ${test_sources})
  get_filename_component(test_name ${test_source} NAME_WE)
  add_executable(${test_name} ${test_source})
  target_compile_options(${test_name} PRIVATE ${strict})
  target_link_libraries(${test_name} PRIVATE core)
  add_test(NAME ${test_name} COMMAND ${test_name})
endforeach()
