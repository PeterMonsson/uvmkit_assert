//------------------------------------------------------------------------------
// Copyright 2025 Peter Monsson
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//------------------------------------------------------------------------------

//------------------------------------------------------------------------------
// Title: uvmkit_assert - SystemVerilog Assertion Macros
//------------------------------------------------------------------------------
// File: uvmkit_assert.sv
//
// A comprehensive set of assertion macros for SystemVerilog verification.
// Inspired by JUnit Assert, these macros provide a familiar and powerful way
// to validate test conditions in both UVM and non-UVM environments.
//
// Only failed assertions produce output. Successful assertions pass silently,
// keeping simulation logs clean and focused on failures.
//
// All macros can be used directly in testbenches and verification components
// across multiple simulators including Verilator, Questa, VCS, and Xcelium.
//
// Example Usage:
// | `uvmkit_assert_true(enable_signal, "Enable must be high")
// | `uvmkit_assert_equals(expected_data, actual_data, "Data mismatch")
// | `uvmkit_assert_not_null(obj, "Object cannot be null")
//
// Simulator Compatibility:
// The library automatically adapts to the target simulator using conditional
// compilation. Stacktrace and error reporting mechanisms are selected based
// on available simulator features.
//------------------------------------------------------------------------------

//------------------------------------------------------------------------------
// Group: Configuration
//------------------------------------------------------------------------------
// These macros can be overridden to customize error reporting and stacktrace
// behavior for different simulators or testing frameworks.

//------------------------------------------------------------------------------
// Macro: uvmkit_stacktrace
//
// Outputs a stacktrace before error messages to help locate the source of
// assertion failures. This macro is automatically configured for different
// simulators:
//
// - Questa, VCS, Xcelium: Uses $stacktrace
// - Verilator: No stacktrace (not supported)
// - Other simulators: Can override with custom implementation
//
// Override Example:
// | // For Aldec Riviera-Pro
// | `define uvmkit_stacktrace $callstack();
//
`ifndef uvmkit_stacktrace
  `ifdef VERILATOR
    `define uvmkit_stacktrace
  `else
    `define uvmkit_stacktrace $stacktrace;
  `endif
`endif

// Internal: uvmkit_error_msg
// Reports error messages to the simulation environment. This macro
// automatically selects between UVM error reporting and SystemVerilog $error
// based on whether UVM is available.
// - UVM environments: Uses `uvm_error for integration with UVM reporting
// - Non-UVM: Uses $error with formatted output
// This macro can be overridden for testing purposes to inject custom error
// handling or capture error messages for validation.
`ifndef uvmkit_error_msg
  `ifdef uvm_error
    `define uvmkit_error_msg(typ, msg) `uvm_error(typ, msg)
  `else
    `define uvmkit_error_msg(typ, msg) $error("[%s] %s", typ, msg);
  `endif
`endif

// Internal: uvmkit_error_msg_fmt (Internal Use Only)
// Internal formatting macro that combines stacktrace output with error
// messages and optional additional context. Not intended for direct use.
`define uvmkit_error_msg_fmt(typ, msg, extra) \
  `uvmkit_stacktrace \
  if (extra != "") begin \
    `uvmkit_error_msg(typ, $sformatf("%s: %s", msg, extra))  \
  end else begin \
    `uvmkit_error_msg(typ, msg)  \
  end

//------------------------------------------------------------------------------
// Group: Failure
//------------------------------------------------------------------------------
// Unconditional test failure macro.

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_fail
//
// Forces a test failure with an optional message. Use this when a condition
// indicates the test should not continue or when a code path that should be
// unreachable is executed.
//
// Parameters:
//   msg - Optional message providing context for the failure (default: "")
//
// Example:
// | case (opcode)
// |   ADD: process_add();
// |   SUB: process_sub();
// |   default: `uvmkit_assert_fail("Invalid opcode")
// | endcase
//
`define uvmkit_assert_fail(msg="")  \
  `uvmkit_error_msg_fmt("uvmkit_assert_fail", "called", msg)

//------------------------------------------------------------------------------
// Group: Boolean Assertions
//------------------------------------------------------------------------------
// Assertions for validating boolean expressions and conditions.

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_true
//
// Asserts that the given expression evaluates to true (non-zero).
// The expression is reduced using bitwise OR to handle multi-bit values.
// Fails if the expression evaluates to false, X, or Z.
//
// Parameters:
//   exp - Expression to evaluate (any integral type)
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_true(data_valid, "Data valid signal must be high")
// | `uvmkit_assert_true(count > 0, "Count must be positive")
// | `uvmkit_assert_true(status[0], "LSB of status must be set")
//
`define uvmkit_assert_true(exp, msg="") \
  begin \
    automatic logic _exp_result; \
    _exp_result = |(exp); \
    if (_exp_result !== 1'b1) begin \
      `uvmkit_error_msg_fmt("uvmkit_assert_true", $sformatf("Expected this expression '%s' to be true, but got 'b%0b", `"exp`", _exp_result), msg) \
    end \
  end

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_false
//
// Asserts that the given expression evaluates to false (zero).
// The expression is reduced using bitwise OR to handle multi-bit values.
// Fails if the expression evaluates to true, X, or Z.
//
// Parameters:
//   exp - Expression to evaluate (any integral type)
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_false(error_flag, "No errors should be flagged")
// | `uvmkit_assert_false(count == 0, "Count should not be zero")
// | `uvmkit_assert_false(busy, "Module should not be busy")
//
`define uvmkit_assert_false(exp, msg="") \
  begin \
    automatic logic _exp_result; \
    _exp_result = |(exp); \
    if (_exp_result !== 1'b0) begin \
      `uvmkit_error_msg_fmt("uvmkit_assert_false", $sformatf("Expected this expression '%s' to be false, but got 'b%0b", `"exp`", _exp_result), msg) \
    end \
  end

//------------------------------------------------------------------------------
// Group: Equality Assertions
//------------------------------------------------------------------------------
// Assertions for comparing values for equality and inequality.
// Uses case equality (===, !==) to properly handle X and Z values.

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_equals
//
// Asserts that two values are equal using case equality (===).
// This checks for exact equality including X and Z states.
// Fails if the values differ in any bit position.
//
// Parameters:
//   a   - First value to compare (any integral type)
//   b   - Second value to compare (any integral type)
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_equals(expected_data, actual_data, "Data mismatch")
// | `uvmkit_assert_equals(state, IDLE, "State should be IDLE")
// | `uvmkit_assert_equals(addr[7:0], 8'hA5, "Address lower byte incorrect")
//
`define uvmkit_assert_equals(a, b, msg="") \
  begin \
    automatic logic _exp_result; \
    _exp_result = (a) === (b); \
    if (_exp_result !== 1'b1) begin  \
      `uvmkit_error_msg_fmt("uvmkit_assert_equals", $sformatf("Expected '%s', but ('b%0b) === ('b%0b) is 'b%0b", `"(a) === (b)`", (a), (b), _exp_result), msg)  \
    end \
  end

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_not_equals
//
// Asserts that two values are not equal using case inequality (!==).
// This checks that values differ in at least one bit position.
// Fails if the values are exactly equal including X and Z states.
//
// Parameters:
//   a   - First value to compare (any integral type)
//   b   - Second value to compare (any integral type)
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_not_equals(new_val, old_val, "Value should have changed")
// | `uvmkit_assert_not_equals(id_a, id_b, "IDs must be unique")
// | `uvmkit_assert_not_equals(status, ERROR, "Status should not be ERROR")
//
`define uvmkit_assert_not_equals(a, b, msg="") \
  begin \
    automatic logic _exp_result; \
    _exp_result = (a) !== (b); \
    if (_exp_result !== 1'b1) begin  \
      `uvmkit_error_msg_fmt("uvmkit_assert_not_equals", $sformatf("Expected '%s', but ('b%0b) !== ('b%0b) is 'b%0b", `"(a) !== (b)`", (a), (b), _exp_result), msg)  \
    end \
  end

//------------------------------------------------------------------------------
// Group: Null Assertions
//------------------------------------------------------------------------------
// Assertions for validating object handle null states.

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_null
//
// Asserts that an object handle is null.
// Fails if the handle points to a valid object.
//
// Parameters:
//   obj - Object handle to check
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_null(optional_config, "Config should not be set")
// | `uvmkit_assert_null(deleted_obj, "Object should have been deleted")
//
`define uvmkit_assert_null(obj, msg="") \
  if ((obj) != null) begin  \
    `uvmkit_error_msg_fmt("uvmkit_assert_null", $sformatf("Expected '%s' to be null, but it is not null", `"obj`"), msg)  \
  end

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_not_null
//
// Asserts that an object handle is not null.
// Fails if the handle is null, indicating that an expected object was not
// created or has been invalidated.
//
// Parameters:
//   obj - Object handle to check
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_not_null(driver, "Driver must be created")
// | `uvmkit_assert_not_null(cfg, "Configuration object required")
// | `uvmkit_assert_not_null(get_object(), "Factory must return valid object")
//
`define uvmkit_assert_not_null(obj, msg="") \
  if ((obj) == null) begin  \
    `uvmkit_error_msg_fmt("uvmkit_assert_not_null", $sformatf("Expected '%s' to not be null, but it is null", `"obj`"), msg)  \
  end

//------------------------------------------------------------------------------
// Group: Identity Assertions
//------------------------------------------------------------------------------
// Assertions for comparing object identity (handle equality).
// These check if two handles refer to the same object instance, not whether
// their contents are equal.

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_same
//
// Asserts that two object handles refer to the same object instance.
// This performs handle comparison, not content comparison.
// Fails if the handles point to different objects.
//
// Parameters:
//   a   - First object handle
//   b   - Second object handle
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_same(cached_obj, retrieved_obj, "Should retrieve cached instance")
// | `uvmkit_assert_same(singleton_a, singleton_b, "Singleton pattern violated")
//
`define uvmkit_assert_same(a, b, msg="") \
  if ((a) != (b)) begin  \
    `uvmkit_error_msg_fmt("uvmkit_assert_same", $sformatf("Expected '%s' and '%s' to be the same object, but they are different", `"a`", `"b`"), msg)  \
  end

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_not_same
//
// Asserts that two object handles refer to different object instances.
// This performs handle comparison, not content comparison.
// Fails if both handles point to the same object.
//
// Parameters:
//   a   - First object handle
//   b   - Second object handle
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_not_same(obj_a, obj_b, "Objects should be independent copies")
// | `uvmkit_assert_not_same(cloned, original, "Clone must be a new instance")
//
`define uvmkit_assert_not_same(a, b, msg="") \
  if ((a) == (b)) begin  \
    `uvmkit_error_msg_fmt("uvmkit_assert_not_same", $sformatf("Expected '%s' and '%s' to be different objects, but they are the same", `"a`", `"b`"), msg)  \
  end

//------------------------------------------------------------------------------
// Group: Real Number Assertions
//------------------------------------------------------------------------------
// Assertions for comparing real (floating-point) values with tolerance.
// Due to floating-point precision limitations, exact equality is rarely
// appropriate. These macros compare values within a specified delta.

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_equals_real
//
// Asserts that two real values are equal within a specified tolerance.
// The assertion passes if the absolute difference between the values
// is less than or equal to delta.
//
// Parameters:
//   expected - Expected real value
//   actual   - Actual real value to compare
//   delta    - Maximum allowed absolute difference (tolerance)
//   msg      - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_equals_real(3.14159, pi_approx, 0.0001, "Pi approximation")
// | `uvmkit_assert_equals_real(expected_voltage, measured, 0.05, "Voltage within 50mV")
// | `uvmkit_assert_equals_real(1.0, result, 1e-6, "Result should be close to 1.0")
//
`define uvmkit_assert_equals_real(expected, actual, delta, msg="") \
  begin \
    real _expected_val; \
    real _actual_val; \
    real _delta_val; \
    real _abs_diff; \
    _expected_val = (expected); \
    _actual_val = (actual); \
    _delta_val = (delta); \
    _abs_diff = (_expected_val > _actual_val) ? (_expected_val - _actual_val) : (_actual_val - _expected_val); \
    if (_abs_diff > _delta_val) begin \
      `uvmkit_error_msg_fmt("uvmkit_assert_equals_real", $sformatf("Expected '%s' and '%s' to be equal within delta %0g, but |%0g - %0g| = %0g", `"expected`", `"actual`", _delta_val, _expected_val, _actual_val, _abs_diff), msg) \
    end \
  end

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_not_equals_real
//
// Asserts that two real values are not equal within a specified tolerance.
// The assertion passes if the absolute difference between the values
// is greater than delta.
//
// Parameters:
//   expected - Expected real value
//   actual   - Actual real value to compare
//   delta    - Minimum required absolute difference
//   msg      - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_not_equals_real(0.0, signal_level, 0.1, "Signal should be non-zero")
// | `uvmkit_assert_not_equals_real(old_temp, new_temp, 1.0, "Temperature should change")
//
`define uvmkit_assert_not_equals_real(expected, actual, delta, msg="") \
  begin \
    real _expected_val; \
    real _actual_val; \
    real _delta_val; \
    real _abs_diff; \
    _expected_val = (expected); \
    _actual_val = (actual); \
    _delta_val = (delta); \
    _abs_diff = (_expected_val > _actual_val) ? (_expected_val - _actual_val) : (_actual_val - _expected_val); \
    if (_abs_diff <= _delta_val) begin \
      `uvmkit_error_msg_fmt("uvmkit_assert_not_equals_real", $sformatf("Expected '%s' and '%s' to not be equal within delta %0g, but |%0g - %0g| = %0g", `"expected`", `"actual`", _delta_val, _expected_val, _actual_val, _abs_diff), msg) \
    end \
  end

//------------------------------------------------------------------------------
// Group: Enum Assertions
//------------------------------------------------------------------------------
// Assertions for comparing enumerated type values.
// These macros provide clear error messages using enum names.

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_equals_enum
//
// Asserts that two enum values are equal.
// Error messages include the enum names for easy debugging.
//
// Parameters:
//   enum_t   - The enumerated type
//   expected - Expected enum value
//   actual   - Actual enum value to compare
//   msg      - Optional message providing context for the assertion (default: "")
//
// Example:
// | typedef enum {IDLE, ACTIVE, ERROR} state_t;
// | state_t current_state;
// | `uvmkit_assert_equals_enum(state_t, IDLE, current_state, "Should be in IDLE")
// | `uvmkit_assert_equals_enum(opcode_t, ADD, decoded_op, "Opcode mismatch")
//
`define uvmkit_assert_equals_enum(enum_t, expected, actual, msg="") \
  begin \
    enum_t _expected; \
    enum_t _actual; \
    _expected = expected; \
    _actual = actual; \
    if (_expected !== _actual) begin \
      `uvmkit_error_msg_fmt("uvmkit_assert_equals_enum", $sformatf("Expected '%s' to equal '%s', but %s !== %s", `"expected`", `"actual`", _expected.name(), _actual.name()), msg) \
    end \
  end

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_not_equals_enum
//
// Asserts that two enum values are not equal.
// Error messages include the enum names for easy debugging.
//
// Parameters:
//   enum_t   - The enumerated type
//   expected - Expected enum value
//   actual   - Actual enum value to compare
//   msg      - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_not_equals_enum(state_t, ERROR, current_state, "Should not be ERROR")
// | `uvmkit_assert_not_equals_enum(priority_t, old_prio, new_prio, "Priority should change")
//
`define uvmkit_assert_not_equals_enum(enum_t, expected, actual, msg="") \
  begin \
    enum_t _expected; \
    enum_t _actual; \
    _expected = expected; \
    _actual = actual; \
    if (_expected === _actual) begin \
      `uvmkit_error_msg_fmt("uvmkit_assert_not_equals_enum", $sformatf("Expected '%s' to not equal '%s', but both are %s", `"expected`", `"actual`", _expected.name()), msg) \
    end \
  end

//------------------------------------------------------------------------------
// Group: String Assertions
//------------------------------------------------------------------------------
// Assertions for comparing string values.
// These macros work with all simulators including Verilator.

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_equals_string
//
// Asserts that two strings are equal.
// The comparison is case-sensitive and checks for exact match.
// Error messages show both expected and actual strings for easy debugging.
//
// Parameters:
//   a   - First string to compare
//   b   - Second string to compare
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_equals_string("IDLE", state_name, "State name mismatch")
// | `uvmkit_assert_equals_string(expected_msg, received_msg, "Message content wrong")
// | `uvmkit_assert_equals_string(get_name(), "my_component", "Name mismatch")
//
`define uvmkit_assert_equals_string(a, b, msg="") \
  begin \
    string _a_str; \
    string _b_str; \
    automatic logic _exp_result; \
    _a_str = (a); \
    _b_str = (b); \
    _exp_result = _a_str == _b_str; \
    if (_exp_result !== 1'b1) begin  \
      `uvmkit_error_msg_fmt("uvmkit_assert_equals_string", $sformatf("Expected strings to be equal:\n  Expected: \"%s\"\n  Actual:   \"%s\"", _a_str, _b_str), msg)  \
    end \
  end

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_not_equals_string
//
// Asserts that two strings are not equal.
// The comparison is case-sensitive.
// Fails if both strings are identical.
//
// Parameters:
//   a   - First string to compare
//   b   - Second string to compare
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | `uvmkit_assert_not_equals_string(prev_name, new_name, "Name should have changed")
// | `uvmkit_assert_not_equals_string("", description, "Description cannot be empty")
//
`define uvmkit_assert_not_equals_string(a, b, msg="") \
  begin \
    string _a_str; \
    string _b_str; \
    automatic logic _exp_result; \
    _a_str = (a); \
    _b_str = (b); \
    _exp_result = _a_str != _b_str; \
    if (_exp_result !== 1'b1) begin  \
      `uvmkit_error_msg_fmt("uvmkit_assert_not_equals_string", $sformatf("Expected strings to be different, but both are:\n  \"%s\"", _a_str), msg)  \
    end \
  end

//------------------------------------------------------------------------------
// Group: UVM Object Assertions
//------------------------------------------------------------------------------
// Assertions for comparing UVM objects using their compare() method.
// These macros are only available when UVM is defined (by including uvm_macros.svh).
// This conditional compilation allows uvmkit_assert to be used in non-UVM environments.

`ifdef uvm_error

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_equals_uvm
//
// Asserts that two UVM objects are equal using their compare() method.
// This performs a deep comparison of object contents based on the
// comparison policy defined by the object's compare() implementation.
//
// The macro automatically handles null checking and provides detailed
// error messages including type information when comparisons fail.
//
// Parameters:
//   a   - First uvm_object to compare (must not be null)
//   b   - Second uvm_object to compare (must not be null)
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | my_transaction expected_txn, actual_txn;
// | `uvmkit_assert_equals_uvm(expected_txn, actual_txn, "Transaction mismatch")
// |
// | uvm_reg expected_reg, actual_reg;
// | `uvmkit_assert_equals_uvm(expected_reg, actual_reg, "Register config differs")
//
`define uvmkit_assert_equals_uvm(a, b, msg="") \
  begin \
    automatic uvm_object _a_obj = a; \
    automatic uvm_object _b_obj = b; \
    bit _compare_result; \
    if (_a_obj == null || _b_obj == null) begin \
      `uvmkit_error_msg_fmt("uvmkit_assert_equals_uvm", "Cannot compare null objects", msg) \
    end else begin \
      _compare_result = _a_obj.compare(_b_obj); \
      if (!_compare_result) begin \
        `uvmkit_error_msg_fmt("uvmkit_assert_equals_uvm", $sformatf("UVM objects do not match:\n  Type: %s vs %s", _a_obj.get_type_name(), _b_obj.get_type_name()), msg) \
      end \
    end \
  end

//------------------------------------------------------------------------------
// Macro: uvmkit_assert_not_equals_uvm
//
// Asserts that two UVM objects are not equal using their compare() method.
// This performs a deep comparison of object contents based on the
// comparison policy defined by the object's compare() implementation.
//
// If both objects are null, the assertion fails (null objects are considered equal).
// If only one object is null, the assertion passes (they are different).
//
// Parameters:
//   a   - First uvm_object to compare
//   b   - Second uvm_object to compare
//   msg - Optional message providing context for the assertion (default: "")
//
// Example:
// | my_transaction prev_txn, new_txn;
// | `uvmkit_assert_not_equals_uvm(prev_txn, new_txn, "Transactions should differ")
// |
// | uvm_sequence_item item_a, item_b;
// | `uvmkit_assert_not_equals_uvm(item_a, item_b, "Items must be unique")
//
`define uvmkit_assert_not_equals_uvm(a, b, msg="") \
  begin \
    automatic uvm_object _a_obj = a; \
    automatic uvm_object _b_obj = b; \
    bit _compare_result; \
    if (_a_obj == null || _b_obj == null) begin \
      // If one or both are null, they are different (unless both are null) \
      if (_a_obj == null && _b_obj == null) begin \
        `uvmkit_error_msg_fmt("uvmkit_assert_not_equals_uvm", "Both objects are null, so they are equal", msg) \
      end \
      // else: one is null and one is not, so they are different - pass \
    end else begin \
      _compare_result = _a_obj.compare(_b_obj); \
      if (_compare_result) begin \
        `uvmkit_error_msg_fmt("uvmkit_assert_not_equals_uvm", $sformatf("UVM objects match, but expected them to be different:\n  Type: %s", _a_obj.get_type_name()), msg) \
      end \
    end \
  end

`endif // uvm_error

//------------------------------------------------------------------------------
// Notes and Future Enhancements
//------------------------------------------------------------------------------
// TODOs pertaining to uvmkit_assert_equals and uvmkit_assert_not_equals:
// - If both inputs are X but their sizes differ, they are not equal. This is
//   correct, but hard to debug. Consider adding size information to error messages.
// - Consider adding format options (decimal, hex, binary) for expression output.
//------------------------------------------------------------------------------

