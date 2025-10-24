/**
 * Unit tests for uvmkit_check object assertion macros
 *
 * Tests the object-related macros (check_null, check_not_null, check_same, check_not_same)
 * using the UVM object stub instead of full UVM library.
 *
 * Uses SVUnit testing framework.
 */

module uvmkit_check_object_unit_test;
  import svunit_pkg::svunit_testcase;

  string name = "uvmkit_check_object_ut";
  svunit_testcase svunit_ut;

  // Override uvmkit_error_msg to capture errors for testing
  bit error_called;
  string last_msg;
  `define uvmkit_error_msg(typ, msg) error_called = 1; last_msg = msg;

  // Include the UVM object stub
  `include "tests/stub/uvm_object.sv"

  // Include uvmkit_check after defining the error override
  `include "uvmkit_check.sv"

  // Define a simple test object
  class test_obj extends uvm_object;
    int value;

    function new(string name = "", int v = 0);
      super.new(name);
      value = v;
    endfunction

    virtual function string get_type_name();
      return "test_obj";
    endfunction

    virtual function bit compare(uvm_object rhs, uvm_comparer comparer = null);
      test_obj r;
      if (!$cast(r, rhs)) return 0;
      return (this.value == r.value);
    endfunction
  endclass

  // Test objects
  test_obj obj1;
  test_obj obj2;
  test_obj obj3;
  test_obj null_obj;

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
    error_called = 0;
    last_msg = "";

    // Create fresh objects for each test
    obj1 = new("obj1", 42);
    obj2 = new("obj2", 42);  // Same value, different object
    obj3 = obj1;              // Same reference
    null_obj = null;
  endtask

  //===================================
  // Here we deconstruct anything we
  // need after running the Unit Tests
  //===================================
  task teardown();
    svunit_ut.teardown();
  endtask

  //===================================
  // All tests are defined between the
  // SVUNIT_TESTS_BEGIN/END macros
  //===================================
  `SVUNIT_TESTS_BEGIN

  //===================================
  // Test: check_null with null object
  //===================================
  `SVTEST(check_null_with_null_object)
    `uvmkit_check_null(null_obj)
    `FAIL_IF(error_called)
  `SVTEST_END

  //===================================
  // Test: check_null with non-null object (should fail)
  //===================================
  `SVTEST(check_null_with_non_null_object)
    `uvmkit_check_null(obj1)
    `FAIL_UNLESS(error_called)
    `FAIL_UNLESS(last_msg != "")
  `SVTEST_END

  //===================================
  // Test: check_null with custom message
  //===================================
  `SVTEST(check_null_with_message)
    `uvmkit_check_null(obj1, "Custom null check failed")
    `FAIL_UNLESS(error_called)
    // Message should contain custom text
    `FAIL_IF(last_msg.len() == 0)
  `SVTEST_END

  //===================================
  // Test: check_not_null with non-null object
  //===================================
  `SVTEST(check_not_null_with_object)
    `uvmkit_check_not_null(obj1)
    `FAIL_IF(error_called)
  `SVTEST_END

  //===================================
  // Test: check_not_null with null object (should fail)
  //===================================
  `SVTEST(check_not_null_with_null)
    `uvmkit_check_not_null(null_obj)
    `FAIL_UNLESS(error_called)
    `FAIL_UNLESS(last_msg != "")
  `SVTEST_END

  //===================================
  // Test: check_not_null with custom message
  //===================================
  `SVTEST(check_not_null_with_message)
    `uvmkit_check_not_null(null_obj, "Object should not be null")
    `FAIL_UNLESS(error_called)
    `FAIL_IF(last_msg.len() == 0)
  `SVTEST_END

  //===================================
  // Test: check_same with same reference
  //===================================
  `SVTEST(check_same_with_same_reference)
    `uvmkit_check_same(obj1, obj3)  // obj3 = obj1
    `FAIL_IF(error_called)
  `SVTEST_END

  //===================================
  // Test: check_same with different references (should fail)
  //===================================
  `SVTEST(check_same_with_different_references)
    `uvmkit_check_same(obj1, obj2)  // Different objects even if same value
    `FAIL_UNLESS(error_called)
    `FAIL_UNLESS(last_msg != "")
  `SVTEST_END

  //===================================
  // Test: check_same with custom message
  //===================================
  `SVTEST(check_same_with_message)
    `uvmkit_check_same(obj1, obj2, "References should be identical")
    `FAIL_UNLESS(error_called)
    `FAIL_IF(last_msg.len() == 0)
  `SVTEST_END

  //===================================
  // Test: check_not_same with different references
  //===================================
  `SVTEST(check_not_same_with_different_references)
    `uvmkit_check_not_same(obj1, obj2)
    `FAIL_IF(error_called)
  `SVTEST_END

  //===================================
  // Test: check_not_same with same reference (should fail)
  //===================================
  `SVTEST(check_not_same_with_same_reference)
    `uvmkit_check_not_same(obj1, obj3)  // obj3 = obj1
    `FAIL_UNLESS(error_called)
    `FAIL_UNLESS(last_msg != "")
  `SVTEST_END

  //===================================
  // Test: check_not_same with custom message
  //===================================
  `SVTEST(check_not_same_with_message)
    `uvmkit_check_not_same(obj1, obj3, "References should be different")
    `FAIL_UNLESS(error_called)
    `FAIL_IF(last_msg.len() == 0)
  `SVTEST_END

  //===================================
  // Test: check_same with both null (same reference to null)
  //===================================
  `SVTEST(check_same_both_null)
    test_obj null_obj2 = null;
    `uvmkit_check_same(null_obj, null_obj2)
    `FAIL_IF(error_called)
  `SVTEST_END

  //===================================
  // Test: check_not_same with both null (should fail - both are null)
  //===================================
  `SVTEST(check_not_same_both_null)
    test_obj null_obj2 = null;
    `uvmkit_check_not_same(null_obj, null_obj2)
    `FAIL_UNLESS(error_called)
  `SVTEST_END

  `SVUNIT_TESTS_END

endmodule
