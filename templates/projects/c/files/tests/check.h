// A check without a test framework: CHECK(cond) prints what failed and counts it, check_result() is 0 when nothing failed, 1 otherwise.
// It must not depend on assert, which a release build removes.
#ifndef CHECK_H
#define CHECK_H

#include <stdio.h>

static int check_failures = 0;

#define CHECK(cond)                                                                 \
  do {                                                                              \
    if (!(cond)) {                                                                  \
      fprintf(stderr, "%s:%d: CHECK(%s) failed\n", __FILE__, __LINE__, #cond);      \
      ++check_failures;                                                             \
    }                                                                               \
  } while (0)

static inline int check_result(void) {
  return check_failures == 0 ? 0 : 1;
}

#endif
