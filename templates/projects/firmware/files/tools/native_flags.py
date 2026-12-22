# Only for C++: Unity is C, and a compiler refuses this standard there. C++11 is what the compiler of the Arduino Uno has.
Import("env")  # noqa: F821
env.Append(CXXFLAGS=["-std=c++11", "-Wall", "-Wextra", "-Werror"])  # noqa: F821
