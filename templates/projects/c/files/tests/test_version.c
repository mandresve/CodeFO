#include <string.h>

#include "check.h"
#include "core/version.h"

int main(void) {
  CHECK(app_version() != NULL);
  CHECK(strcmp(app_version(), "0.1.0") == 0);
  return check_result();
}
