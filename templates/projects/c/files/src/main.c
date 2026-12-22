// The command line: it only reads arguments and prints.
#include <stdio.h>
#include <string.h>

#include "core/version.h"

int main(int argc, char **argv) {
  if (argc == 2 && strcmp(argv[1], "info") == 0) {
    printf("%s %s\n", "@SLUG@", app_version());
    return 0;
  }
  fprintf(stderr, "usage: @SLUG@ info\n");
  return 2;
}
