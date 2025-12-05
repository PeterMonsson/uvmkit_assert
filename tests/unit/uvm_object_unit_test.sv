`include "svunit_defines.svh"

module uvm_object_unit_test;
  import svunit_pkg::svunit_testcase;

  string name = "uvm_object_ut";
  svunit_testcase svunit_ut;

  //===================================
  // This is the UUT that we're
  // running the Unit Tests on
  //===================================
  `include "uvm_object.sv"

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
  //===================================
  `SVUNIT_TESTS_BEGIN

    `SVTEST(uvm_object_new_test)
      uvm_object obj;
      obj = new("test_obj");
      `FAIL_IF(obj == null)
    `SVTEST_END

    `SVTEST(uvm_object_get_name_test)
      uvm_object obj;
      string obj_name;
      bit name_match;
      obj = new("my_object");
      obj_name = obj.get_name();
      name_match = (obj_name == "my_object");
      `FAIL_UNLESS(name_match)
    `SVTEST_END

    `SVTEST(uvm_object_get_name_empty_test)
      uvm_object obj;
      string obj_name;
      bit name_match;
      obj = new("");
      obj_name = obj.get_name();
      name_match = (obj_name == "");
      `FAIL_UNLESS(name_match)
    `SVTEST_END

    `SVTEST(uvm_object_get_name_default_test)
      uvm_object obj;
      string obj_name;
      bit name_match;
      obj = new();
      obj_name = obj.get_name();
      name_match = (obj_name == "");
      `FAIL_UNLESS(name_match)
    `SVTEST_END

    `SVTEST(uvm_object_get_type_name_test)
      uvm_object obj;
      string type_name;
      bit type_match;
      obj = new("test");
      type_name = obj.get_type_name();
      type_match = (type_name == "uvm_object");
      `FAIL_UNLESS(type_match)
    `SVTEST_END

    `SVTEST(uvm_object_compare_same_object_test)
      uvm_object obj;
      bit result;
      obj = new("test");
      result = obj.compare(obj);
      `FAIL_UNLESS(result == 1)
    `SVTEST_END

    `SVTEST(uvm_object_compare_null_test)
      uvm_object obj;
      bit result;
      obj = new("test");
      result = obj.compare(null);
      `FAIL_UNLESS(result == 0)
    `SVTEST_END

    `SVTEST(uvm_object_compare_different_objects_test)
      uvm_object obj1, obj2;
      bit result;
      obj1 = new("obj1");
      obj2 = new("obj2");
      // Base uvm_objects should compare equal (no fields to compare)
      result = obj1.compare(obj2);
      `FAIL_UNLESS(result == 1)
    `SVTEST_END

  `SVUNIT_TESTS_END

endmodule
