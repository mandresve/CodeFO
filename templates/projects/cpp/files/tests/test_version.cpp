#include <cstring>

#include "check.h"
#include "core/version.h"

int main() {
  CHECK(app::version() != nullptr);
  CHECK(std::strcmp(app::version(), "0.1.0") == 0);
  return check_result();
}
