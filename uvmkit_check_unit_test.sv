`include "svunit_defines.svh"

module uvmkit_check_unit_test;
  import svunit_pkg::svunit_testcase;

  string name = "uvmkit_check_ut";
  svunit_testcase svunit_ut;

  //
  // Helper function to test message output
  //
  function int endswith(string a, string b);
    // checks if string A ends-with string B
    int len_a, len_b;
    len_a = a.len();
    len_b = b.len();
    if(len_b > len_a)
      return 0;
    if(a.substr(len_a - len_b, len_a - 1) == b)
      return 1;
    return 0;
  endfunction

  //===================================
  // This is the UUT that we're 
  // running the Unit Tests on
  //===================================
  bit error_called;
  string last_msg;
  `define uvmkit_error_msg(typ, msg) error_called = 1; last_msg = msg; 
  `include "uvmkit_check.sv"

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
      `uvmkit_check_fail()
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(true_test)
      `uvmkit_check_true(1)
      `FAIL_IF(error_called)
      `uvmkit_check_true(0)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(true_x_test_1)
      `uvmkit_check_true(1'bx)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(true_x_test_2)
      `uvmkit_check_true(32'bx)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(additional_error_message)
      bit ok;
      `uvmkit_check_true(0, "This may be due to argument passed to check")
      `FAIL_UNLESS(error_called)
      ok = endswith(last_msg, "argument passed to check");
      `FAIL_UNLESS(ok)
    `SVTEST_END

    `SVTEST(false_test)
      `uvmkit_check_false(0)
      `FAIL_IF(error_called)
      `uvmkit_check_false(1)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

    `SVTEST(false_x_test_1)
      `uvmkit_check_false(1'bx)
      `FAIL_UNLESS(error_called)
    `SVTEST_END

//  int a;
//  logic [7:0] b;
//  initial begin
//    a = 1;
//    `uvmkit_check_equals(a, 1)
//    `uvmkit_check_equals(a, 2)
//    `uvmkit_check_equals(b, 1, "This may be due to argument passed to check")
//    `uvmkit_check_equals(b, 9'bx)
//    b = 1;
//    `uvmkit_check_equals(b, 32'bx)
//  end

  `SVUNIT_TESTS_END

endmodule
