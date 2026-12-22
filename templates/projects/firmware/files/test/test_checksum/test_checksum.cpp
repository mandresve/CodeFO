#include <core/checksum.h>
#include <string.h>
#include <unity.h>

static uint8_t sum(const char* body) {
  return core::checksum(body, strlen(body));
}

void setUp() {}
void tearDown() {}

static void test_the_examples_of_the_protocol() {
  TEST_ASSERT_EQUAL_HEX8(0x63, sum("T,1500,23750"));
  TEST_ASSERT_EQUAL_HEX8(0x48, sum("S,25000"));
  TEST_ASSERT_EQUAL_HEX8(0x50, sum("P"));
  TEST_ASSERT_EQUAL_HEX8(0x3E, sum("A,S"));
  TEST_ASSERT_EQUAL_HEX8(0x16, sum("E,range"));
}

static void test_an_empty_body_is_zero() {
  TEST_ASSERT_EQUAL_HEX8(0, sum(""));
}

int main() {
  UNITY_BEGIN();
  RUN_TEST(test_the_examples_of_the_protocol);
  RUN_TEST(test_an_empty_body_is_zero);
  return UNITY_END();
}
