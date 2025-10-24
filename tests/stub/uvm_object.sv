// UVM Object Stub for Unit Testing
//
// This is a minimal implementation of uvm_object that provides just enough
// functionality for testing uvmkit_check macros without requiring the full
// UVM library. This stub implements the core methods needed for object
// testing and comparison.
//
// Usage:
//   `include "tests/stub/uvm_object.sv"
//
// Supported features:
//   - Object naming (get_name, set_name)
//   - Object comparison (compare, copy, clone)
//   - Type name queries (get_type_name)
//   - Basic object identity checks
//
// Not implemented (not needed for uvmkit_check):
//   - Field automation macros
//   - Printing/recording infrastructure
//   - Configuration database
//   - Factory registration

virtual class uvm_object;

  // Internal state
  protected string m_inst_name;

  // Constructor
  function new(string name = "");
    m_inst_name = name;
  endfunction

  // Object name accessors
  virtual function string get_name();
    return m_inst_name;
  endfunction

  virtual function void set_name(string name);
    m_inst_name = name;
  endfunction

  // Type information (stub - override in derived classes if needed)
  virtual function string get_type_name();
    return "uvm_object";
  endfunction

  // Comparison methods
  // Note: Base implementation always returns 0 (not equal)
  // Derived classes should override to implement actual comparison logic
  virtual function bit compare(uvm_object rhs, uvm_comparer comparer = null);
    return 0;
  endfunction

  // Returns 1 if this object is equal to rhs
  virtual function bit is_equal(uvm_object rhs);
    return compare(rhs);
  endfunction

  // Copy methods
  // Note: Stub implementations - override in derived classes for deep copy
  virtual function void copy(uvm_object rhs);
    if (rhs == null) return;
    m_inst_name = rhs.get_name();
  endfunction

  // Clone creates a new object and copies this object's data into it
  virtual function uvm_object clone();
    uvm_object tmp;
    // In real UVM, this uses factory; stub version just returns null
    // Derived classes can override to create actual clones
    return null;
  endfunction

  // Convert to string (stub implementation)
  virtual function string convert2string();
    return $sformatf("{%s}", get_name());
  endfunction

  // Print object (stub implementation)
  virtual function void print();
    $display("%s", convert2string());
  endfunction

endclass

// Stub comparer class (referenced by compare method signature)
// In real UVM this has extensive comparison infrastructure
class uvm_comparer;
  // Empty stub - just needs to exist for type checking
endclass
