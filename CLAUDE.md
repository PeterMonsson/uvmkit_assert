# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**uvmkit_assert** is a SystemVerilog assertion library inspired by JUnit Assert. It provides a comprehensive set of macros for validating test conditions in verification environments, supporting both UVM and non-UVM workflows across multiple simulators.

### Design Philosophy

1. **Familiarity** - API mirrors JUnit Assert to leverage existing testing knowledge
2. **Simplicity** - Header-only macro library with zero dependencies
3. **Universality** - Works with and without UVM, across multiple simulators
4. **Clarity** - Only failures produce output; successes are silent
5. **Safety** - Type-specific macros prevent common comparison errors

## Architecture

### Core Components

#### 1. Configuration Layer (`src/uvmkit_assert.sv` lines 1-98)

**Purpose**: Provides customizable infrastructure for error reporting and stacktraces.

**Key Macros**:
- `uvmkit_stacktrace` - Simulator-specific stacktrace output (lines 48-54)
- `uvmkit_error_msg` - Error reporting (UVM vs non-UVM) (lines 73-79)
- `uvmkit_error_msg_fmt` - Internal formatting macro (lines 92-98)

**Design Pattern**: Uses `ifndef` guards to allow external overrides for testing and simulator customization.

#### 2. Assertion Groups (`src/uvmkit_assert.sv` lines 100-628)

Organized by functionality (mirroring JUnit organization):

| Group | Lines | Purpose |
|-------|-------|---------|
| Failure | 100-123 | Unconditional test failure |
| Boolean Assertions | 125-178 | True/false validation |
| Equality Assertions | 180-236 | Value comparison with case equality |
| Null Assertions | 238-281 | Object handle null checks |
| Identity Assertions | 283-330 | Object reference comparison |
| Real Number Assertions | 332-402 | Floating-point comparison with tolerance |
| Enum Assertions | 404-464 | Enumerated type comparison with names |
| String Assertions | 466-529 | String comparison (Verilator-compatible) |
| UVM Object Assertions | 531-618 | Deep object comparison via compare() |

**Design Pattern**: Each macro follows this structure:
```systemverilog
`define uvmkit_assert_<name>(<params>, msg="") \
  begin \
    // 1. Declare automatic variables for evaluation
    // 2. Evaluate expressions once (avoid multiple evaluation side effects)
    // 3. Check condition
    // 4. Call uvmkit_error_msg_fmt with descriptive message on failure
  end
```

### Simulator Compatibility Strategy

#### Conditional Compilation

The library uses preprocessor directives to adapt to different environments:

1. **UVM Detection**: `ifdef uvm_error` determines if UVM is available
2. **Simulator Detection**: `ifdef VERILATOR` customizes for Verilator
3. **Override Points**: `ifndef` guards allow user customization

#### Stacktrace Handling

| Simulator | Implementation | Status |
|-----------|----------------|--------|
| Questa/VCS/Xcelium | `$stacktrace` | Built-in |
| Verilator | Empty macro | No stacktrace support |
| Riviera-Pro | User override | Requires `define uvmkit_stacktrace $callstack()` |

### Testing Infrastructure

#### Unit Tests (`tests/unit/uvmkit_assert_unit_test.sv`)

**Strategy**: Override `uvmkit_error_msg` to capture errors for validation.

**Pattern**:
```systemverilog
bit error_called;
string last_msg;

`define uvmkit_error_msg(typ, msg) \
  error_called = 1; \
  last_msg = msg;

`include "uvmkit_assert.sv"

// Test both success and failure paths
`SVTEST(test_check_equals)
  error_called = 0;
  `uvmkit_assert_equals(5, 5, "should pass")
  `FAIL_IF(error_called)  // Success: no error

  error_called = 0;
  `uvmkit_assert_equals(5, 3, "should fail")
  `FAIL_UNLESS(error_called)  // Failure: error called
`SVTEST_END
```

**Framework**: Uses SVUnit for test organization and execution.

## Development Guidelines

### Documentation Standards

This project follows **Natural Docs** style, similar to UVM documentation:

#### File Header Format
```systemverilog
//------------------------------------------------------------------------------
// Title: Brief title
//------------------------------------------------------------------------------
// File: filename.sv
//
// Multi-paragraph description of the file's purpose.
// Can include usage examples and important notes.
//------------------------------------------------------------------------------
```

#### Group Format
```systemverilog
//------------------------------------------------------------------------------
// Group: Group Name
//------------------------------------------------------------------------------
// Description of what this group contains and its purpose.
```

#### Macro Format
```systemverilog
//------------------------------------------------------------------------------
// Macro: macro_name
//
// Brief description of what the macro does.
// Additional details about behavior and edge cases.
//
// Parameters:
//   param1 - Description of first parameter
//   param2 - Description of second parameter
//   msg    - Optional message providing context (default: "")
//
// Example:
// | `macro_name(arg1, arg2, "context message")
// | `macro_name(expr, "another example")
//
`define macro_name(param1, param2, msg="") \
  // implementation
```

### Code Style

#### Macro Naming Convention
- Prefix: `uvmkit_assert_`
- Format: `uvmkit_assert_<operation>[_<type>]`
- Examples: `uvmkit_assert_equals`, `uvmkit_assert_equals_real`, `uvmkit_assert_equals_uvm`

#### Internal Variables
- Prefix with underscore: `_exp_result`, `_a_str`
- Use `automatic` for proper scoping: `automatic logic _exp_result;`
- Evaluate expressions once to avoid side effects

#### Error Messages
- Include expression text using backtick-quote: `` `"exp`" ``
- Show expected vs actual values when relevant
- Use `$sformatf` for formatted output
- Include type information for objects

### Development Workflow

#### Running Tests

```bash
# Standard method (recommended)
SVUNIT_INSTALL=$PWD/../svunit \
PATH=$PATH:$PWD/../svunit/bin \
runSVUnit -c -Wno-WIDTH -o obj_dir

# With additional include paths
SVUNIT_INSTALL=$PWD/../svunit \
PATH=$PATH:$PWD/../svunit/bin \
runSVUnit -c -Wno-WIDTH -o obj_dir \
  -c_arg "-I../src" -c_arg "-I../tests/stub"
```

**Note**: The buildSVUnit + verilator-cli.py approach mentioned in older documentation does not currently work.

#### Adding New Assertions

1. **Choose the appropriate group** or create a new one
2. **Write the macro** following the existing pattern
3. **Document thoroughly** using Natural Docs style
4. **Add unit tests** covering success and failure cases
5. **Update README.md** assertion reference table
6. **Test across simulators** if possible

#### Example: Adding a New Assertion

```systemverilog
//------------------------------------------------------------------------------
// Macro: uvmkit_assert_range
//
// Asserts that a value falls within a specified range [min, max] inclusive.
//
// Parameters:
//   value - Value to check
//   min   - Minimum acceptable value (inclusive)
//   max   - Maximum acceptable value (inclusive)
//   msg   - Optional message providing context (default: "")
//
// Example:
// | `uvmkit_assert_range(temperature, -40, 125, "Temperature out of spec")
// | `uvmkit_assert_range(count, 0, 100, "Count must be 0-100")
//
`define uvmkit_assert_range(value, min, max, msg="") \
  begin \
    automatic int _value = value; \
    automatic int _min = min; \
    automatic int _max = max; \
    if (_value < _min || _value > _max) begin \
      `uvmkit_error_msg_fmt("uvmkit_assert_range", \
        $sformatf("Expected '%s' (%0d) to be in range [%0d, %0d]", \
        `"value`", _value, _min, _max), msg) \
    end \
  end
```

### Testing Guidelines

#### Test Coverage Requirements

Each assertion macro must have tests for:

1. **Success case** - Assertion passes without error
2. **Failure case** - Assertion fails and calls error handler
3. **Edge cases** - Boundary conditions, X/Z states (for logic), null (for objects)
4. **Message handling** - Both with and without custom messages

#### Test Naming Convention

```systemverilog
`SVTEST(test_<macro_name>_<scenario>)
  // Test implementation
`SVTEST_END
```

Examples:
- `test_check_equals_success`
- `test_check_equals_failure`
- `test_check_equals_with_x_values`

### Common Pitfalls

#### 1. Multiple Expression Evaluation

**Problem**: Macros evaluate parameters multiple times, causing side effects.

**Bad**:
```systemverilog
`define bad_macro(exp) \
  if ((exp) !== 1'b1) $error("Failed: %b", (exp));
// 'exp' evaluated twice!
```

**Good**:
```systemverilog
`define good_macro(exp) \
  begin \
    automatic logic _result = (exp); \
    if (_result !== 1'b1) $error("Failed: %b", _result);
  end
```

#### 2. Case vs Logical Equality

**Problem**: Using `==` instead of `===` misses X/Z mismatches.

**Always use case equality** (`===`, `!==`) for hardware comparisons:
- Distinguishes X from 0/1
- Distinguishes Z from 0/1
- More precise for verification

#### 3. Real Number Exact Comparison

**Problem**: Floating-point precision makes exact equality unreliable.

**Solution**: Always use `uvmkit_assert_equals_real` with appropriate delta:
```systemverilog
// Bad
`uvmkit_assert_equals(voltage, 3.3, "voltage check")  // Don't do this with reals

// Good
`uvmkit_assert_equals_real(3.3, voltage, 0.01, "voltage check")
```

## Build System

### SVUnit Integration

- **Framework**: SVUnit (http://agilesoc.com/open-source-projects/svunit/)
- **Test Discovery**: Automatic via `buildSVUnit` or `runSVUnit`
- **File List**: `.svunit.f` (auto-generated, do not edit manually)
- **Output**: `obj_dir/` (Verilator build artifacts)

### Dependencies

#### Required
- SVUnit framework (must be in `../svunit/`)
- SystemVerilog simulator (Verilator, Questa, etc.)

#### Optional
- Python virtual environment in `../.code_agent/` (for alternative build method)
- verilator-cli.py wrapper (currently not functional)

## Git Workflow

### Branch Structure
- `main` - Stable releases
- `documentation` - Documentation updates (current branch)
- Feature branches - Named descriptively

### Commit Guidelines
- Keep commits focused and atomic
- Reference issue numbers when applicable
- Follow conventional commit format when possible

## Future Enhancements

### Potential Additions

1. **Array Assertions**
   - `uvmkit_assert_array_equals`
   - `uvmkit_assert_array_contains`

2. **Size Information in Errors**
   - Show bit widths when X-value comparisons fail
   - Help debug size mismatches

3. **Format Options**
   - Decimal, hex, binary output selection
   - User-configurable via macro override

4. **Performance Assertions**
   - `uvmkit_assert_time_limit` - Execution time bounds
   - Cycle count validation

5. **Coverage Integration**
   - Track which assertions fired
   - Report assertion coverage metrics

## Resources

### External Documentation
- [JUnit Assert JavaDoc](https://junit.org/junit4/javadoc/4.13.2/org/junit/Assert.html) - Inspiration
- [UVM 1.2 Documentation](https://uvmkit.com/uvm-1.2/docs/) - Documentation style reference
- [SVUnit Documentation](http://agilesoc.com/open-source-projects/svunit/) - Testing framework

### Internal Documentation
- `README.md` - User-facing documentation
- `src/uvmkit_assert.sv` - Source code with Natural Docs comments
- `tests/unit/uvmkit_assert_unit_test.sv` - Test examples

## Debugging Tips

### Viewing Stacktraces

If stacktraces aren't appearing:
1. Check simulator support (Verilator doesn't support `$stacktrace`)
2. Verify simulator-specific macro (e.g., Riviera-Pro needs `$callstack()`)
3. Override `uvmkit_stacktrace` before including the library

### Capturing Error Messages

For debugging or testing:
```systemverilog
string captured_errors[$];

`define uvmkit_error_msg(typ, msg) \
  captured_errors.push_back($sformatf("[%s] %s", typ, msg));

`include "uvmkit_assert.sv"

// Now all errors are captured in captured_errors queue
```

### Common Error Messages

| Error Type | Cause | Solution |
|------------|-------|----------|
| "Cannot compare null objects" | UVM compare with null | Add null checks before comparison |
| "Expected...but got 'bx" | X/Z state in boolean check | Verify signal initialization |
| Expression evaluation issues | Side effects in macro args | Check for functions with side effects |

---

**Last Updated**: 2025-11-20
**For Claude Code**: When making changes, always update this file to reflect new patterns or architectural decisions.
