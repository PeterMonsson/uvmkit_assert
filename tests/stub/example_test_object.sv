// Example Test Object - demonstrates how to use the UVM object stub
//
// This file shows how to create test objects that extend the uvm_object stub
// for use in unit tests. You can use this as a template for your own test objects.

`include "tests/stub/uvm_object.sv"

// Simple test object with a single integer value
class simple_test_obj extends uvm_object;
  int value;

  function new(string name = "", int v = 0);
    super.new(name);
    value = v;
  endfunction

  virtual function string get_type_name();
    return "simple_test_obj";
  endfunction

  // Implement comparison based on value
  virtual function bit compare(uvm_object rhs, uvm_comparer comparer = null);
    simple_test_obj r;
    if (!$cast(r, rhs)) return 0;
    return (this.value == r.value);
  endfunction

  virtual function string convert2string();
    return $sformatf("simple_test_obj{name='%s', value=%0d}", get_name(), value);
  endfunction

  virtual function void copy(uvm_object rhs);
    simple_test_obj r;
    super.copy(rhs);
    if ($cast(r, rhs)) begin
      this.value = r.value;
    end
  endfunction
endclass

// More complex test object with multiple fields
class packet_obj extends uvm_object;
  bit [7:0] addr;
  bit [31:0] data;
  bit       write_en;

  function new(string name = "");
    super.new(name);
    addr = 0;
    data = 0;
    write_en = 0;
  endfunction

  virtual function string get_type_name();
    return "packet_obj";
  endfunction

  // Implement comparison for all fields
  virtual function bit compare(uvm_object rhs, uvm_comparer comparer = null);
    packet_obj r;
    if (!$cast(r, rhs)) return 0;
    return (this.addr == r.addr) &&
           (this.data == r.data) &&
           (this.write_en == r.write_en);
  endfunction

  virtual function string convert2string();
    return $sformatf("packet_obj{name='%s', addr=0x%02x, data=0x%08x, write=%b}",
                     get_name(), addr, data, write_en);
  endfunction

  virtual function void copy(uvm_object rhs);
    packet_obj r;
    super.copy(rhs);
    if ($cast(r, rhs)) begin
      this.addr = r.addr;
      this.data = r.data;
      this.write_en = r.write_en;
    end
  endfunction
endclass

// Example usage in tests:
//
// module test_example;
//   initial begin
//     simple_test_obj obj1 = new("obj1", 42);
//     simple_test_obj obj2 = new("obj2", 42);
//     simple_test_obj obj3 = obj1;
//
//     // Test null checks
//     `uvmkit_check_not_null(obj1)
//
//     // Test reference equality
//     `uvmkit_check_same(obj1, obj3)        // Pass - same reference
//     `uvmkit_check_not_same(obj1, obj2)    // Pass - different references
//
//     // Test value comparison (if you implement equals macro for objects)
//     assert(obj1.compare(obj2));           // Pass - same values
//     assert(obj1.compare(obj3));           // Pass - same object
//
//     // Packet example
//     packet_obj pkt1 = new("pkt1");
//     pkt1.addr = 8'h10;
//     pkt1.data = 32'hDEADBEEF;
//     pkt1.write_en = 1;
//
//     packet_obj pkt2 = new("pkt2");
//     pkt2.copy(pkt1);  // Deep copy
//
//     `uvmkit_check_not_same(pkt1, pkt2)    // Pass - different objects
//     assert(pkt1.compare(pkt2));           // Pass - same values after copy
//   end
// endmodule
