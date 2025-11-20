# uvmkit_check

**A comprehensive set of assertion macros for SystemVerilog verification**, inspired by [JUnit Assert](https://junit.org/junit4/javadoc/4.13.2/org/junit/Assert.html).

uvmkit_check provides a familiar and powerful way to validate test conditions in both UVM and non-UVM environments. Only failed assertions produce output, keeping simulation logs clean and focused on actual failures.

## Features

- **JUnit-Inspired API** - Familiar assertion methods for developers coming from software testing
- **Universal Compatibility** - Works with and without UVM
- **Multi-Simulator Support** - Verilator, Questa, VSC (Verilab Simvision), and Xcelium
- **Comprehensive Assertions** - Boolean, equality, null checks, identity, real numbers, enums, strings, and UVM objects
- **Clean Output** - Only failures are reported; successful assertions pass silently
- **Detailed Error Messages** - Clear, actionable feedback when assertions fail
- **Type-Safe Comparisons** - Specialized macros for different data types
- **Automatic Stacktraces** - Context for debugging failures (simulator-dependent)

## Quick Start

### Basic Usage

```systemverilog
// Include the library
`include "uvmkit_check.sv"

module my_test;
  initial begin
    logic [7:0] data = 8'hA5;
    logic ready = 1'b1;
    string name = "my_component";

    // Boolean assertions
    `uvmkit_check_true(ready, "Ready signal must be high")
    `uvmkit_check_false(error, "No errors should occur")

    // Equality assertions
    `uvmkit_check_equals(data, 8'hA5, "Data mismatch")
    `uvmkit_check_not_equals(count, 0, "Count should be non-zero")

    // String assertions
    `uvmkit_check_equals_string(name, "my_component", "Name mismatch")

    // Null checks
    `uvmkit_check_not_null(my_object, "Object must exist")
  end
endmodule
```

### With UVM

```systemverilog
`include "uvm_macros.svh"
import uvm_pkg::*;
`include "uvmkit_check.sv"

class my_test extends uvm_test;
  `uvm_component_utils(my_test)

  function void run_phase(uvm_phase phase);
    my_transaction expected, actual;

    // UVM object comparison using compare()
    `uvmkit_check_equals_uvm(expected, actual, "Transaction mismatch")

    // All other assertions work the same
    `uvmkit_check_equals(actual.addr, 32'h1000, "Address incorrect")
  endfunction
endclass
```

## Installation

1. Copy `src/uvmkit_check.sv` to your project
2. Include it in your testbench:
   ```systemverilog
   `include "uvmkit_check.sv"
   ```

That's it! The library is header-only (macro-based) with no additional dependencies.

## Assertion Reference

### Failure

| Macro | Description |
|-------|-------------|
| `uvmkit_check_fail(msg)` | Forces unconditional test failure |

### Boolean Assertions

| Macro | Description |
|-------|-------------|
| `uvmkit_check_true(exp, msg)` | Asserts expression evaluates to true (non-zero) |
| `uvmkit_check_false(exp, msg)` | Asserts expression evaluates to false (zero) |

### Equality Assertions

| Macro | Description |
|-------|-------------|
| `uvmkit_check_equals(a, b, msg)` | Asserts two values are equal using case equality (===) |
| `uvmkit_check_not_equals(a, b, msg)` | Asserts two values are not equal using case inequality (!==) |

### Null Assertions

| Macro | Description |
|-------|-------------|
| `uvmkit_check_null(obj, msg)` | Asserts object handle is null |
| `uvmkit_check_not_null(obj, msg)` | Asserts object handle is not null |

### Identity Assertions

| Macro | Description |
|-------|-------------|
| `uvmkit_check_same(a, b, msg)` | Asserts two handles refer to the same object instance |
| `uvmkit_check_not_same(a, b, msg)` | Asserts two handles refer to different object instances |

### Real Number Assertions

| Macro | Description |
|-------|-------------|
| `uvmkit_check_equals_real(expected, actual, delta, msg)` | Asserts real values are equal within tolerance |
| `uvmkit_check_not_equals_real(expected, actual, delta, msg)` | Asserts real values differ by more than tolerance |

### Enum Assertions

| Macro | Description |
|-------|-------------|
| `uvmkit_check_equals_enum(enum_t, expected, actual, msg)` | Asserts enum values are equal |
| `uvmkit_check_not_equals_enum(enum_t, expected, actual, msg)` | Asserts enum values are not equal |

### String Assertions

| Macro | Description |
|-------|-------------|
| `uvmkit_check_equals_string(a, b, msg)` | Asserts strings are equal (case-sensitive) |
| `uvmkit_check_not_equals_string(a, b, msg)` | Asserts strings are not equal |

### UVM Object Assertions

| Macro | Description |
|-------|-------------|
| `uvmkit_check_equals_uvm(a, b, msg)` | Asserts UVM objects are equal using compare() |
| `uvmkit_check_not_equals_uvm(a, b, msg)` | Asserts UVM objects are not equal using compare() |

*Note: UVM assertions only available when UVM is included*

## Detailed Examples

### Boolean Assertions

```systemverilog
bit enable = 1'b1;
bit [3:0] status = 4'b0000;

`uvmkit_check_true(enable, "Enable must be high")
`uvmkit_check_true(count > 0, "Count must be positive")
`uvmkit_check_false(status[0], "Error bit must be clear")
```

### Equality with X/Z Handling

```systemverilog
// Uses case equality (===) to properly handle X and Z
logic [7:0] data = 8'bxxxx_1010;
logic [7:0] expected = 8'bxxxx_1010;

`uvmkit_check_equals(data, expected, "Match including X states")
```

### Real Number Comparisons

```systemverilog
real voltage = 3.301;
real target = 3.300;
real tolerance = 0.05;

// Passes: |3.301 - 3.300| = 0.001 < 0.05
`uvmkit_check_equals_real(target, voltage, tolerance, "Voltage in range")
```

### Enum Comparisons

```systemverilog
typedef enum {IDLE, ACTIVE, ERROR} state_t;
state_t current_state = IDLE;

`uvmkit_check_equals_enum(state_t, IDLE, current_state, "Should be IDLE")
// Error output includes enum names: "Expected IDLE but got ACTIVE"
```

### Object Identity vs Equality

```systemverilog
my_class obj_a, obj_b, obj_c;
obj_a = new();
obj_b = obj_a;  // Same object
obj_c = new();  // Different object

`uvmkit_check_same(obj_a, obj_b, "Should reference same object")     // PASS
`uvmkit_check_not_same(obj_a, obj_c, "Should be different objects")  // PASS
```

## Simulator Compatibility

### Stacktrace Support

| Simulator | Stacktrace | Method |
|-----------|------------|--------|
| Questa    | ✅ Yes | `$stacktrace` |
| VSC       | ✅ Yes | `$stacktrace` |
| Xcelium   | ✅ Yes | `$stacktrace` |
| Verilator | ❌ No  | Not supported |
| Riviera-Pro | ⚙️ Custom | Override `uvmkit_stacktrace` macro |

### Custom Stacktrace Configuration

For simulators with different stacktrace commands:

```systemverilog
// Before including uvmkit_check.sv
`define uvmkit_stacktrace $callstack();
`include "uvmkit_check.sv"
```

### Error Reporting

The library automatically detects UVM and uses the appropriate error mechanism:

- **With UVM**: Uses `uvm_error` for integration with UVM reporting system
- **Without UVM**: Uses SystemVerilog `$error` with formatted output

## Comparison to JUnit Assert

If you're familiar with JUnit, here's the mapping:

| JUnit Assert | uvmkit_check | Notes |
|--------------|--------------|-------|
| `fail()` | `uvmkit_check_fail()` | Unconditional failure |
| `assertTrue()` | `uvmkit_check_true()` | Boolean validation |
| `assertFalse()` | `uvmkit_check_false()` | Boolean validation |
| `assertEquals()` | `uvmkit_check_equals()` | Case equality (===) |
| `assertNotEquals()` | `uvmkit_check_not_equals()` | Case inequality (!==) |
| `assertNull()` | `uvmkit_check_null()` | Null check |
| `assertNotNull()` | `uvmkit_check_not_null()` | Not null check |
| `assertSame()` | `uvmkit_check_same()` | Reference equality |
| `assertNotSame()` | `uvmkit_check_not_same()` | Reference inequality |
| `assertEquals(double, delta)` | `uvmkit_check_equals_real()` | Floating-point with tolerance |

## Advanced Usage

### Custom Error Handling (Testing)

For unit testing uvmkit_check itself or capturing errors:

```systemverilog
// Override error reporting before including
`define uvmkit_error_msg(typ, msg) \
  begin \
    error_count++; \
    last_error_msg = msg; \
  end

`include "uvmkit_check.sv"
```

### Message Parameter Best Practices

The `msg` parameter is always optional but recommended:

```systemverilog
// Less helpful - just shows what failed
`uvmkit_check_equals(data, expected)

// More helpful - provides context
`uvmkit_check_equals(data, expected, "AXI read data mismatch at address 0x1000")

// Dynamic messages
`uvmkit_check_true(valid, $sformatf("Cycle %0d: valid must be high", cycle))
```

## Development

### Running Unit Tests

```bash
SVUNIT_INSTALL=$PWD/../svunit \
PATH=$PATH:$PWD/../svunit/bin \
runSVUnit -c -Wno-WIDTH -o obj_dir
```

### Requirements

- [SVUnit](http://agilesoc.com/open-source-projects/svunit/) testing framework
- SystemVerilog simulator (Verilator recommended for development)

## Documentation

- **Source Documentation**: Natural Docs style comments in `src/uvmkit_check.sv`
- **API Reference**: See [Assertion Reference](#assertion-reference) above
- **Examples**: See [examples/](examples/) directory (if available)

## Contributing

Contributions are welcome! Please ensure:

1. All new assertions include comprehensive documentation
2. Unit tests are added for new features
3. Code works across supported simulators
4. Follow existing naming conventions

## License

[Specify your license here]

## Credits

Inspired by [JUnit Assert](https://junit.org/junit4/javadoc/4.13.2/org/junit/Assert.html) from the Java testing ecosystem.

## Support

- **Issues**: [GitHub Issues](https://github.com/your-repo/uvmkit_check/issues)
- **Documentation**: See source code comments in Natural Docs format
- **Examples**: Check the test suite in `tests/` directory
