# UVM Object Stub

This directory contains a minimal UVM object implementation for unit testing without requiring the full UVM library.

## Files

- `uvm_object.sv` - Base UVM object stub class
- `example_test_object.sv` - Example of how to create test objects

## Usage in Unit Tests

### Basic Usage

```systemverilog
`include "tests/stub/uvm_object.sv"

// Create a test object class
class my_test_obj extends uvm_object;
  int value;

  function new(string name = "", int v = 0);
    super.new(name);
    value = v;
  endfunction

  virtual function string get_type_name();
    return "my_test_obj";
  endfunction

  virtual function bit compare(uvm_object rhs, uvm_comparer comparer = null);
    my_test_obj r;
    if (!$cast(r, rhs)) return 0;
    return (this.value == r.value);
  endfunction
endclass

// Use in tests
my_test_obj obj1 = new("obj1", 42);
my_test_obj obj2 = new("obj2", 42);
my_test_obj obj3 = obj1;  // Same reference

`uvmkit_check_not_null(obj1, "Object should not be null")
`uvmkit_check_same(obj1, obj3, "Should be same reference")
`uvmkit_check_not_same(obj1, obj2, "Should be different references")
```

### Testing with Null Objects

```systemverilog
my_test_obj null_obj = null;

`uvmkit_check_null(null_obj, "Expected null object")
```

## Implemented Features

The stub provides:
- ✅ Object naming (`get_name()`, `set_name()`)
- ✅ Type information (`get_type_name()`)
- ✅ Object comparison (`compare()`, `is_equal()`)
- ✅ Copy/clone methods (basic implementation)
- ✅ String conversion (`convert2string()`, `print()`)

## Not Implemented

The following UVM features are NOT in the stub (and not needed for uvmkit_check):
- ❌ Field automation macros (`uvm_field_*`)
- ❌ Factory registration/creation
- ❌ Configuration database
- ❌ Reporting infrastructure
- ❌ Transaction recording
- ❌ Packing/unpacking

## Compatibility

This stub is designed to be API-compatible with real UVM objects for the methods used by uvmkit_check macros. You can:

1. Test with the stub during development
2. Switch to real UVM for integration testing
3. Use conditional compilation to support both:

```systemverilog
`ifndef UVM_VERSION
  `include "tests/stub/uvm_object.sv"
`endif
```

## Extending the Stub

If you need additional UVM object methods:

1. Add them to `uvm_object.sv` as virtual functions
2. Provide stub implementations that work for testing
3. Document what's supported vs. what's a stub

Keep the stub minimal - only add what you actually need for testing.
