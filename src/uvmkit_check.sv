// This define is used by uvmkit checks to output the stacktrace before the error message. The stacktrace output works with Questa, VSC and Xcelium. 
// It can be overriden by users of other simulators such as Aldec Riviera-Pro. For example Riviera-Pro users can use this define:
//     `define uvmkit_stacktrace $callstack();

`ifndef uvmkit_stacktrace
  `ifdef VERILATOR
    `define uvmkit_stacktrace
  `else
    `define uvmkit_stacktrace $stacktrace;
  `endif
`endif

// Use ifndef here so that we can inject testability to the checks
`ifndef uvmkit_error_msg
  `ifdef UVMKIT_HAS_UVM
    `define uvmkit_error_msg(typ, msg) `uvm_error(typ, msg)
  `else
    `define uvmkit_error_msg(typ, msg) $error("[%s] %s", typ, msg);
  `endif
`endif

// For internal use only
`define uvmkit_error_msg_fmt(typ, msg, extra) \
  `uvmkit_stacktrace \
  if (extra != "") begin \
    `uvmkit_error_msg(typ, $sformatf("%s: %s", msg, extra))  \
  end else begin \
    `uvmkit_error_msg(typ, msg)  \
  end

`define uvmkit_check_fail(msg="")  \
  `uvmkit_error_msg_fmt("uvmkit_check_fail", "called", msg)

`define uvmkit_check_true(exp, msg="") \
  begin \
    automatic logic _exp_result; \
    _exp_result = |(exp); \
    if (_exp_result !== 1'b1) begin \
      `uvmkit_error_msg_fmt("uvmkit_check_true", $sformatf("Expected this expression '%s' to be true, but got 'b%0b", `"exp`", _exp_result), msg) \
    end \
  end

`define uvmkit_check_false(exp, msg="") \
  begin \
    automatic logic _exp_result; \
    _exp_result = |(exp); \
    if (_exp_result !== 1'b0) begin \
      `uvmkit_error_msg_fmt("uvmkit_check_false", $sformatf("Expected this expression '%s' to be false, but got 'b%0b", `"exp`", _exp_result), msg) \
    end \
  end

`define uvmkit_check_equals(a, b, msg="") \
  begin \
    automatic logic _exp_result; \
    _exp_result = (a) === (b); \
    if (_exp_result !== 1'b1) begin  \
      `uvmkit_error_msg_fmt("uvmkit_check_equals", $sformatf("Expected '%s', but ('b%0b) === ('b%0b) is 'b%0b", `"(a) === (b)`", (a), (b), _exp_result), msg)  \
    end \
  end

`define uvmkit_check_not_equals(a, b, msg="") \
  begin \
    automatic logic _exp_result; \
    _exp_result = (a) !== (b); \
    if (_exp_result !== 1'b1) begin  \
      `uvmkit_error_msg_fmt("uvmkit_check_not_equals", $sformatf("Expected '%s', but ('b%0b) !== ('b%0b) is 'b%0b", `"(a) !== (b)`", (a), (b), _exp_result), msg)  \
    end \
  end

`define uvmkit_check_null(obj, msg="") \
  if ((obj) != null) begin  \
    `uvmkit_error_msg_fmt("uvmkit_check_null", $sformatf("Expected '%s' to be null, but it is not null", `"obj`"), msg)  \
  end

`define uvmkit_check_not_null(obj, msg="") \
  if ((obj) == null) begin  \
    `uvmkit_error_msg_fmt("uvmkit_check_not_null", $sformatf("Expected '%s' to not be null, but it is null", `"obj`"), msg)  \
  end

`define uvmkit_check_same(a, b, msg="") \
  if ((a) != (b)) begin  \
    `uvmkit_error_msg_fmt("uvmkit_check_same", $sformatf("Expected '%s' and '%s' to be the same object, but they are different", `"a`", `"b`"), msg)  \
  end

`define uvmkit_check_not_same(a, b, msg="") \
  if ((a) == (b)) begin  \
    `uvmkit_error_msg_fmt("uvmkit_check_not_same", $sformatf("Expected '%s' and '%s' to be different objects, but they are the same", `"a`", `"b`"), msg)  \
  end

`define uvmkit_check_equals_real(expected, actual, delta, msg="") \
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
      `uvmkit_error_msg_fmt("uvmkit_check_equals_real", $sformatf("Expected '%s' and '%s' to be equal within delta %0g, but |%0g - %0g| = %0g", `"expected`", `"actual`", _delta_val, _expected_val, _actual_val, _abs_diff), msg) \
    end \
  end

`define uvmkit_check_not_equals_real(expected, actual, delta, msg="") \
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
      `uvmkit_error_msg_fmt("uvmkit_check_not_equals_real", $sformatf("Expected '%s' and '%s' to not be equal within delta %0g, but |%0g - %0g| = %0g", `"expected`", `"actual`", _delta_val, _expected_val, _actual_val, _abs_diff), msg) \
    end \
  end

`define uvmkit_check_equals_enum(enum_t, expected, actual, msg="") \
  begin \
    enum_t _expected; \
    enum_t _actual; \
    _expected = expected; \
    _actual = actual; \
    if (_expected !== _actual) begin \
      `uvmkit_error_msg_fmt("uvmkit_check_equals_enum", $sformatf("Expected '%s' to equal '%s', but %s !== %s", `"expected`", `"actual`", _expected.name(), _actual.name()), msg) \
    end \
  end

`define uvmkit_check_not_equals_enum(enum_t, expected, actual, msg="") \
  begin \
    enum_t _expected; \
    enum_t _actual; \
    _expected = expected; \
    _actual = actual; \
    if (_expected === _actual) begin \
      `uvmkit_error_msg_fmt("uvmkit_check_not_equals_enum", $sformatf("Expected '%s' to not equal '%s', but both are %s", `"expected`", `"actual`", _expected.name()), msg) \
    end \
  end


// String-specific comparison macros (work with all simulators including Verilator)
`define uvmkit_check_equals_string(a, b, msg="") \
  begin \
    string _a_str; \
    string _b_str; \
    automatic logic _exp_result; \
    _a_str = (a); \
    _b_str = (b); \
    _exp_result = _a_str == _b_str; \
    if (_exp_result !== 1'b1) begin  \
      `uvmkit_error_msg_fmt("uvmkit_check_equals_string", $sformatf("Expected strings to be equal:\n  Expected: \"%s\"\n  Actual:   \"%s\"", _a_str, _b_str), msg)  \
    end \
  end

`define uvmkit_check_not_equals_string(a, b, msg="") \
  begin \
    string _a_str; \
    string _b_str; \
    automatic logic _exp_result; \
    _a_str = (a); \
    _b_str = (b); \
    _exp_result = _a_str != _b_str; \
    if (_exp_result !== 1'b1) begin  \
      `uvmkit_error_msg_fmt("uvmkit_check_not_equals_string", $sformatf("Expected strings to be different, but both are:\n  \"%s\"", _a_str), msg)  \
    end \
  end

//===================================
// UVM Object Comparison Macros
//===================================
// These macros are only available when UVM is defined by including uvm_macros.svh.
// This allows uvmkit_check to be used in environments without UVM.

`ifdef uvm_error

// uvmkit_check_equals_uvm - Checks if two UVM objects are equal using compare()
// Parameters:
//   a   - First uvm_object to compare
//   b   - Second uvm_object to compare
//   msg - Optional message to append to error output
`define uvmkit_check_equals_uvm(a, b, msg="") \
  begin \
    automatic uvm_object _a_obj = a; \
    automatic uvm_object _b_obj = b; \
    bit _compare_result; \
    if (_a_obj == null || _b_obj == null) begin \
      `uvmkit_error_msg_fmt("uvmkit_check_equals_uvm", "Cannot compare null objects", msg) \
    end else begin \
      _compare_result = _a_obj.compare(_b_obj); \
      if (!_compare_result) begin \
        `uvmkit_error_msg_fmt("uvmkit_check_equals_uvm", $sformatf("UVM objects do not match:\n  Type: %s vs %s", _a_obj.get_type_name(), _b_obj.get_type_name()), msg) \
      end \
    end \
  end

// uvmkit_check_not_equals_uvm - Checks if two UVM objects are not equal using compare()
// Parameters:
//   a   - First uvm_object to compare
//   b   - Second uvm_object to compare
//   msg - Optional message to append to error output
`define uvmkit_check_not_equals_uvm(a, b, msg="") \
  begin \
    automatic uvm_object _a_obj = a; \
    automatic uvm_object _b_obj = b; \
    bit _compare_result; \
    if (_a_obj == null || _b_obj == null) begin \
      // If one or both are null, they are different (unless both are null) \
      if (_a_obj == null && _b_obj == null) begin \
        `uvmkit_error_msg_fmt("uvmkit_check_not_equals_uvm", "Both objects are null, so they are equal", msg) \
      end \
      // else: one is null and one is not, so they are different - pass \
    end else begin \
      _compare_result = _a_obj.compare(_b_obj); \
      if (_compare_result) begin \
        `uvmkit_error_msg_fmt("uvmkit_check_not_equals_uvm", $sformatf("UVM objects match, but expected them to be different:\n  Type: %s", _a_obj.get_type_name()), msg) \
      end \
    end \
  end

`endif // uvm_error

// TODOs pertaining to uvmkit_check_equals and uvmkit_check_not_equals
// TODO: if both inputs are x but their sizes differ, then this is not equal. this is correct, but hard to debug. can we add size information to each expression or is this too hard?
// TODO: optionally have decimal, hex or binary output for the components of the expression.

