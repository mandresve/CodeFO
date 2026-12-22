// A check without a test framework: CHECK(cond) prints what failed and counts it,
// check_result() is 0 when nothing failed, 1 otherwise. It must not depend on
// assert, which a release build removes.
#pragma once

#include <cstdio>

namespace check {
inline int& failures() {
  static int count = 0;
  return count;
}
}  // namespace check

#define CHECK(cond)                                                                     \
  do {                                                                                  \
    if (!(cond)) {                                                                      \
      std::fprintf(stderr, "%s:%d: CHECK(%s) failed\n", __FILE__, __LINE__, #cond);     \
      ++check::failures();                                                              \
    }                                                                                   \
  } while (0)

inline int check_result() {
  return check::failures() == 0 ? 0 : 1;
}
