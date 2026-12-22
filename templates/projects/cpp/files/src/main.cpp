// The command line: it only reads arguments and prints.
#include <cstdio>
#include <cstring>

#include "core/version.h"

int main(int argc, char** argv) {
  if (argc == 2 && std::strcmp(argv[1], "info") == 0) {
    std::printf("%s %s\n", "@SLUG@", app::version());
    return 0;
  }
  std::fprintf(stderr, "usage: @SLUG@ info\n");
  return 2;
}
