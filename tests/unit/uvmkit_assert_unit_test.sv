`include "svunit_defines.svh"

module uvmkit_assert_unit_test;
  import svunit_pkg::svunit_testcase;

  string name = "uvmkit_assert_ut";
  svunit_testcase svunit_ut;

  //
  // Helper function to test message output
  //
  function bit endswith(string a, string b);
    // checks if string A ends-with string B
    int len_a, len_b;
    len_a = a.len();
    len_b = b.len();
    if(len_b > len_a)
      return 1'b0;
    if(a.substr(len_a - len_b, len_a - 1) == b)
      return 1'b1;
    return 1'b0;
  endfunction

  //===================================
  // This is the UUT that we're 
  // running the Unit Tests on
  //===================================
  bit error_called;
  string last_msg;
  `define uvmkit_error_msg(typ, msg) error_called = 1; last_msg = msg;
  `define uvm_error
  `include "uvmkit_assert.sv"
  `include "packet.sv"

  //===================================
  // Test enum type for enum comparisons
  //===================================
  typedef enum {RED, GREEN, BLUE, YELLOW} color_e;

  //===================================
  // Build
  //===================================
  function void build();
    svunit_ut = new(name);
  endfunction


  //===================================
  // Setup for running the Unit Tests
  //===================================
  task setup();
    svunit_ut.setup();
    /* Place Setup Code Here */
    error_called = 0;
    last_msg = "";
  endtask


  //===================================
  // Here we deconstruct anything we 
  // need after running the Unit Tests
  //===================================
  task teardown();
    svunit_ut.teardown();
    /* Place Teardown Code Here */

  endtask


  //===================================
  // All tests are defined between the
  // SVUNIT_TESTS_BEGIN/END macros
  //
  // Each individual test must be
  // defined between `SVTEST(_NAME_)
  // `SVTEST_END
  //
  // i.e.
  //   `SVTEST(mytest)
  //     <test code>
  //   `SVTEST_END
  //===================================
  `SVUNIT_TESTS_BEGIN

    `SVTEST(fail_called)
      `uvmkit_assert_fail()
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(true_test)
      `uvmkit_assert_true(1)
      `FAIL_IF(error_called)
      `uvmkit_assert_true(0)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(true_x_test_1)
      `uvmkit_assert_true(1'bx)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(true_x_test_2)
      `uvmkit_assert_true(32'bx)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(additional_error_message)
      bit ok;
      `uvmkit_assert_true(0, "This may be due to argument passed to check")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "argument passed to check");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(true_z_test)
      `uvmkit_assert_true(1'bz)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(false_test)
      `uvmkit_assert_false(0)
      `FAIL_IF(error_called)
      `uvmkit_assert_false(1)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    // 2-state simulators convert x and z to 0, making these tests invalid
    `ifndef VERILATOR
    `SVTEST(false_x_test_1)
      `uvmkit_assert_false(1'bx)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(false_z_test)
      `uvmkit_assert_false(1'bz)
      `FAIL_UNLESS(error_called)
    `SVTEST_END
    `endif

    `SVTEST(equals_basic_test)
      `uvmkit_assert_equals(1, 1)
      `FAIL_IF(error_called)
      `uvmkit_assert_equals(0, 0)
      `FAIL_IF(error_called)
      `uvmkit_assert_equals(1, 0)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_different_widths)
      `uvmkit_assert_equals(8'h5A, 8'h5A)
      `FAIL_IF(error_called)
      `uvmkit_assert_equals(4'b1010, 4'b1010)
      `FAIL_IF(error_called)
      `uvmkit_assert_equals(8'hFF, 4'hF)
      `FAIL_UNLESS(error_called)
    `SVTEST_END


    `SVTEST(equals_x_values)
      `uvmkit_assert_equals(1'bx, 1'bx)
      `FAIL_IF(error_called)
      `uvmkit_assert_equals(8'bx, 8'bx)
      `FAIL_IF(error_called)
      `uvmkit_assert_equals(1'bx, 1'b0)
      `FAIL_UNLESS(error_called)
      error_called = 0;
      `uvmkit_assert_equals(8'hx5, 8'h05)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_z_values)
      `uvmkit_assert_equals(1'bz, 1'bz)
      `FAIL_IF(error_called)
      `uvmkit_assert_equals(1'bz, 1'b0)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_with_message)
      bit ok;
      `uvmkit_assert_equals(1, 0, "Values should be equal")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Values should be equal");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(not_equals_basic_test)
      `uvmkit_assert_not_equals(1, 0)
      `FAIL_IF(error_called)
      `uvmkit_assert_not_equals(0, 1)
      `FAIL_IF(error_called)
      `uvmkit_assert_not_equals(1, 1)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_different_widths)
      `uvmkit_assert_not_equals(8'hAA, 8'h55)
      `FAIL_IF(error_called)
      `uvmkit_assert_not_equals(8'hFF, 4'hA)
      `FAIL_IF(error_called)
      `uvmkit_assert_not_equals(4'hF, 4'hF)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_x_values)
      `uvmkit_assert_not_equals(1'bx, 1'b0)
      `FAIL_IF(error_called)
      `uvmkit_assert_not_equals(8'hxA, 8'h0A)
      `FAIL_IF(error_called)
      `uvmkit_assert_not_equals(1'bx, 1'bx)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_z_values)
      `uvmkit_assert_not_equals(1'bz, 1'b0)
      `FAIL_IF(error_called)
      `uvmkit_assert_not_equals(1'bz, 1'bz)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_with_message)
      bit ok;
      `uvmkit_assert_not_equals(5, 5, "Values should not be equal")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Values should not be equal");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(null_basic_test)
      string s;
      s = null;
      `uvmkit_assert_null(s)
      `FAIL_IF(error_called)
      s = "not null";
      `uvmkit_assert_null(s)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(null_with_message)
      bit ok;
      string s = "not null";
      `uvmkit_assert_null(s, "String should be null")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "String should be null");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(not_null_basic_test)
      string s = "not null";
      `uvmkit_assert_not_null(s)
      `FAIL_IF(error_called)
      s = null;
      `uvmkit_assert_not_null(s)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_null_with_message)
      bit ok;
      string s = null;
      `uvmkit_assert_not_null(s, "String should not be null")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "String should not be null");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(null_with_class_object)
      // Test with a class object
      svunit_testcase obj;
      obj = null;
      `uvmkit_assert_null(obj)
      `FAIL_IF(error_called)
      obj = new("test");
      `uvmkit_assert_null(obj)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_null_with_class_object)
      // Test with a class object
      svunit_testcase obj;
      obj = new("test");
      `uvmkit_assert_not_null(obj)
      `FAIL_IF(error_called)
      obj = null;
      `uvmkit_assert_not_null(obj)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(same_basic_test)
      // Test with class objects
      svunit_testcase obj1, obj2;
      obj1 = new("test1");
      obj2 = obj1; // Same object
      `uvmkit_assert_same(obj1, obj2)
      `FAIL_IF(error_called)
      obj2 = new("test2"); // Different object
      `uvmkit_assert_same(obj1, obj2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(same_with_strings)
      // Test with string objects
      string s1, s2;
      s1 = "hello";
      s2 = s1; // Same reference
      `uvmkit_assert_same(s1, s2)
      `FAIL_IF(error_called)
      s2 = "world"; // Different string
      `uvmkit_assert_same(s1, s2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(same_with_null)
      // Test with null objects
      svunit_testcase obj1, obj2;
      obj1 = null;
      obj2 = null;
      `uvmkit_assert_same(obj1, obj2)
      `FAIL_IF(error_called)
      obj1 = new("test");
      `uvmkit_assert_same(obj1, obj2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(same_with_message)
      bit ok;
      svunit_testcase obj1, obj2;
      obj1 = new("test1");
      obj2 = new("test2");
      `uvmkit_assert_same(obj1, obj2, "Objects should be the same")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Objects should be the same");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(not_same_basic_test)
      // Test with class objects
      svunit_testcase obj1, obj2;
      obj1 = new("test1");
      obj2 = new("test2"); // Different objects
      `uvmkit_assert_not_same(obj1, obj2)
      `FAIL_IF(error_called)
      obj2 = obj1; // Same object
      `uvmkit_assert_not_same(obj1, obj2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_same_with_strings)
      // Test with string objects
      string s1, s2;
      s1 = "hello";
      s2 = "world"; // Different strings
      `uvmkit_assert_not_same(s1, s2)
      `FAIL_IF(error_called)
      s2 = s1; // Same reference
      `uvmkit_assert_not_same(s1, s2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_same_with_null)
      // Test with null and non-null objects
      svunit_testcase obj1, obj2;
      obj1 = new("test");
      obj2 = null;
      `uvmkit_assert_not_same(obj1, obj2)
      `FAIL_IF(error_called)
      obj1 = null;
      `uvmkit_assert_not_same(obj1, obj2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_same_with_message)
      bit ok;
      svunit_testcase obj1, obj2;
      obj1 = new("test");
      obj2 = obj1;
      `uvmkit_assert_not_same(obj1, obj2, "Objects should be different")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Objects should be different");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(equals_real_basic_test)
      real a, b;
      a = 1.0;
      b = 1.0;
      `uvmkit_assert_equals_real(a, b, 0.001)
      `FAIL_IF(error_called)
      a = 1.0;
      b = 1.001;
      `uvmkit_assert_equals_real(a, b, 0.002)
      `FAIL_IF(error_called)
      a = 1.0;
      b = 1.5;
      `uvmkit_assert_equals_real(a, b, 0.1)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_real_exact_match)
      real a, b;
      a = 3.14159;
      b = 3.14159;
      `uvmkit_assert_equals_real(a, b, 0.0)
      `FAIL_IF(error_called)
    `SVTEST_END

    `SVTEST(equals_real_at_boundary)
      real a, b;
      // Test at exact boundary - should pass
      a = 1.0;
      b = 1.001;
      `uvmkit_assert_equals_real(a, b, 0.001)
      `FAIL_IF(error_called)
      // Test just over boundary - should fail
      error_called = 0;
      a = 1.0;
      b = 1.0011;
      `uvmkit_assert_equals_real(a, b, 0.001)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_real_negative_values)
      real a, b;
      a = -5.5;
      b = -5.51;
      `uvmkit_assert_equals_real(a, b, 0.02)
      `FAIL_IF(error_called)
      a = -5.5;
      b = -5.6;
      `uvmkit_assert_equals_real(a, b, 0.05)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_real_opposite_signs)
      real a, b;
      a = 1.0;
      b = -1.0;
      `uvmkit_assert_equals_real(a, b, 3.0)
      `FAIL_IF(error_called)
      error_called = 0;
      `uvmkit_assert_equals_real(a, b, 1.0)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_real_with_message)
      bit ok;
      real a, b;
      a = 1.0;
      b = 2.0;
      `uvmkit_assert_equals_real(a, b, 0.5, "Real values should be close")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Real values should be close");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(equals_real_small_delta)
      real a, b;
      a = 0.0001;
      b = 0.0002;
      `uvmkit_assert_equals_real(a, b, 0.0001)
      `FAIL_IF(error_called)
      error_called = 0;
      `uvmkit_assert_equals_real(a, b, 0.00005)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_real_basic_test)
      real a, b;
      a = 1.0;
      b = 2.0;
      `uvmkit_assert_not_equals_real(a, b, 0.5)
      `FAIL_IF(error_called)
      a = 1.0;
      b = 1.5;
      `uvmkit_assert_not_equals_real(a, b, 0.1)
      `FAIL_IF(error_called)
      a = 1.0;
      b = 1.001;
      `uvmkit_assert_not_equals_real(a, b, 0.002)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_real_exact_match)
      real a, b;
      a = 3.14159;
      b = 3.14159;
      `uvmkit_assert_not_equals_real(a, b, 0.0)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_real_at_boundary)
      real a, b;
      // Test just over boundary - should pass
      a = 1.0;
      b = 1.0011;
      `uvmkit_assert_not_equals_real(a, b, 0.001)
      `FAIL_IF(error_called)
      // Test at exact boundary - should fail
      error_called = 0;
      a = 1.0;
      b = 1.001;
      `uvmkit_assert_not_equals_real(a, b, 0.001)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_real_negative_values)
      real a, b;
      a = -5.5;
      b = -5.6;
      `uvmkit_assert_not_equals_real(a, b, 0.05)
      `FAIL_IF(error_called)
      error_called = 0;
      a = -5.5;
      b = -5.51;
      `uvmkit_assert_not_equals_real(a, b, 0.02)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_real_opposite_signs)
      real a, b;
      a = 1.0;
      b = -1.0;
      `uvmkit_assert_not_equals_real(a, b, 1.0)
      `FAIL_IF(error_called)
      error_called = 0;
      `uvmkit_assert_not_equals_real(a, b, 3.0)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_real_with_message)
      bit ok;
      real a, b;
      a = 1.0;
      b = 1.0;
      `uvmkit_assert_not_equals_real(a, b, 0.5, "Real values should be different")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Real values should be different");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(not_equals_real_small_delta)
      real a, b;
      a = 0.0001;
      b = 0.0002;
      `uvmkit_assert_not_equals_real(a, b, 0.00005)
      `FAIL_IF(error_called)
      error_called = 0;
      `uvmkit_assert_not_equals_real(a, b, 0.0001)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_enum_basic_test)
      color_e c1, c2;
      c1 = RED;
      c2 = RED;
      `uvmkit_assert_equals_enum(color_e, c1, c2)
      `FAIL_IF(error_called)
      c1 = GREEN;
      c2 = BLUE;
      `uvmkit_assert_equals_enum(color_e, c1, c2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_enum_with_constants)
      color_e c1;
      c1 = YELLOW;
      `uvmkit_assert_equals_enum(color_e, c1, YELLOW)
      `FAIL_IF(error_called)
      error_called = 0;
      `uvmkit_assert_equals_enum(color_e, c1, RED)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_enum_with_message)
      bit ok;
      color_e c1, c2;
      c1 = RED;
      c2 = GREEN;
      `uvmkit_assert_equals_enum(color_e, c1, c2, "Colors should match")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Colors should match");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(not_equals_enum_basic_test)
      color_e c1, c2;
      c1 = RED;
      c2 = GREEN;
      `uvmkit_assert_not_equals_enum(color_e, c1, c2)
      `FAIL_IF(error_called)
      c1 = BLUE;
      c2 = BLUE;
      `uvmkit_assert_not_equals_enum(color_e, c1, c2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_enum_with_constants)
      color_e c1;
      c1 = YELLOW;
      `uvmkit_assert_not_equals_enum(color_e, c1, RED)
      `FAIL_IF(error_called)
      error_called = 0;
      `uvmkit_assert_not_equals_enum(color_e, c1, YELLOW)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_enum_with_message)
      bit ok;
      color_e c1, c2;
      c1 = GREEN;
      c2 = GREEN;
      `uvmkit_assert_not_equals_enum(color_e, c1, c2, "Colors should be different")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Colors should be different");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(equals_string_basic_test)
      string s1, s2;
      s1 = "hello";
      s2 = "hello";
      `uvmkit_assert_equals_string(s1, s2)
      `FAIL_IF(error_called)
      s1 = "world";
      s2 = "hello";
      `uvmkit_assert_equals_string(s1, s2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_string_empty)
      string s1, s2;
      s1 = "";
      s2 = "";
      `uvmkit_assert_equals_string(s1, s2)
      `FAIL_IF(error_called)
      s1 = "";
      s2 = "not empty";
      `uvmkit_assert_equals_string(s1, s2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_string_with_spaces)
      string s1, s2;
      s1 = "hello world";
      s2 = "hello world";
      `uvmkit_assert_equals_string(s1, s2)
      `FAIL_IF(error_called)
      s1 = "hello world";
      s2 = "hello  world";
      `uvmkit_assert_equals_string(s1, s2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_string_case_sensitive)
      string s1, s2;
      s1 = "Hello";
      s2 = "hello";
      `uvmkit_assert_equals_string(s1, s2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_string_with_message)
      bit ok;
      string s1, s2;
      s1 = "expected";
      s2 = "actual";
      `uvmkit_assert_equals_string(s1, s2, "Strings should match")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Strings should match");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(not_equals_string_basic_test)
      string s1, s2;
      s1 = "hello";
      s2 = "world";
      `uvmkit_assert_not_equals_string(s1, s2)
      `FAIL_IF(error_called)
      s1 = "same";
      s2 = "same";
      `uvmkit_assert_not_equals_string(s1, s2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_string_empty)
      string s1, s2;
      s1 = "";
      s2 = "not empty";
      `uvmkit_assert_not_equals_string(s1, s2)
      `FAIL_IF(error_called)
      s1 = "";
      s2 = "";
      `uvmkit_assert_not_equals_string(s1, s2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_string_case_sensitive)
      string s1, s2;
      s1 = "Hello";
      s2 = "hello";
      `uvmkit_assert_not_equals_string(s1, s2)
      `FAIL_IF(error_called)
    `SVTEST_END

    `SVTEST(not_equals_string_with_message)
      bit ok;
      string s1, s2;
      s1 = "same";
      s2 = "same";
      `uvmkit_assert_not_equals_string(s1, s2, "Strings should be different")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Strings should be different");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(equals_uvm_basic_test)
      packet p1, p2;
      p1 = new("p1");
      p2 = new("p2");
      // Same values should pass
      p1.addr = 32'h1234;
      p1.data = 64'hDEADBEEF;
      p1.id = 4'h5;
      p2.addr = 32'h1234;
      p2.data = 64'hDEADBEEF;
      p2.id = 4'h5;
      `uvmkit_assert_equals_uvm(p1, p2)
      `FAIL_IF(error_called)
      // Different values should fail
      error_called = 0;
      p2.addr = 32'h5678;
      `uvmkit_assert_equals_uvm(p1, p2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_uvm_null_test)
      packet p1, p2;
      p1 = new("p1");
      p2 = null;
      `uvmkit_assert_equals_uvm(p1, p2)
      `FAIL_UNLESS(error_called)
      error_called = 0;
      p1 = null;
      p2 = null;
      `uvmkit_assert_equals_uvm(p1, p2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_uvm_same_object_test)
      packet p1, p2;
      p1 = new("p1");
      p1.addr = 32'h1234;
      p2 = p1;  // Same object reference
      `uvmkit_assert_equals_uvm(p1, p2)
      `FAIL_IF(error_called)
    `SVTEST_END

    `SVTEST(equals_uvm_type_mismatch_test)
      packet p1;
      uvm_object obj;
      p1 = new("p1");
      obj = new("obj");
      `uvmkit_assert_equals_uvm(p1, obj)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(equals_uvm_with_message)
      bit ok;
      packet p1, p2;
      p1 = new("p1");
      p2 = new("p2");
      p1.addr = 32'h1234;
      p2.addr = 32'h5678;
      `uvmkit_assert_equals_uvm(p1, p2, "Packets should match")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Packets should match");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(not_equals_uvm_basic_test)
      packet p1, p2;
      p1 = new("p1");
      p2 = new("p2");
      // Different values should pass
      p1.addr = 32'h1234;
      p2.addr = 32'h5678;
      `uvmkit_assert_not_equals_uvm(p1, p2)
      `FAIL_IF(error_called)
      // Same values should fail
      error_called = 0;
      p2.addr = 32'h1234;
      p1.data = 64'hDEAD;
      p2.data = 64'hDEAD;
      p1.id = 4'h1;
      p2.id = 4'h1;
      `uvmkit_assert_not_equals_uvm(p1, p2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_uvm_null_test)
      packet p1, p2;
      p1 = new("p1");
      p2 = null;
      `uvmkit_assert_not_equals_uvm(p1, p2)
      `FAIL_IF(error_called)
    `SVTEST_END

    `SVTEST(not_equals_uvm_both_null_test)
      packet p1, p2;
      p1 = null;
      p2 = null;
      `uvmkit_assert_not_equals_uvm(p1, p2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_uvm_same_object_test)
      packet p1, p2;
      p1 = new("p1");
      p1.addr = 32'h1234;
      p2 = p1;  // Same object reference
      `uvmkit_assert_not_equals_uvm(p1, p2)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(not_equals_uvm_with_message)
      bit ok;
      packet p1, p2;
      p1 = new("p1");
      p2 = new("p2");
      p1.addr = 32'h1234;
      p1.data = 64'hDEAD;
      p1.id = 4'h5;
      p2.addr = 32'h1234;
      p2.data = 64'hDEAD;
      p2.id = 4'h5;
      `uvmkit_assert_not_equals_uvm(p1, p2, "Packets should be different")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "Packets should be different");
      `FAIL_UNLESS(ok)
    `SVTEST_END

  `SVUNIT_TESTS_END

endmodule
