//-----------------------------------------------------------------------------
// packet - Example UVM object for testing uvmkit_check UVM comparison macros
//-----------------------------------------------------------------------------
// This is a simple example class derived from uvm_object that demonstrates
// how to implement do_compare() for field-level comparison.
//-----------------------------------------------------------------------------

`include "uvm_object.sv"

class packet extends uvm_object;

  // Packet fields
  bit [31:0] addr;
  bit [63:0] data;
  bit [3:0]  id;

  //-----------------------------------------------------------------------------
  // Constructor
  //-----------------------------------------------------------------------------
  function new(string name = "");
    super.new(name);
    addr = 0;
    data = 0;
    id = 0;
  endfunction

  //-----------------------------------------------------------------------------
  // get_type_name - Returns the type identifier for this object
  //-----------------------------------------------------------------------------
  virtual function string get_type_name();
    return "packet";
  endfunction

  //-----------------------------------------------------------------------------
  // do_compare - Compares all fields of this packet with rhs
  //-----------------------------------------------------------------------------
  virtual function bit do_compare(uvm_object rhs);
    packet rhs_packet;

    // Cast to packet type
    if (!$cast(rhs_packet, rhs)) begin
      return 0;  // Type mismatch
    end

    // Compare all fields
    if (this.addr != rhs_packet.addr) return 0;
    if (this.data != rhs_packet.data) return 0;
    if (this.id != rhs_packet.id) return 0;

    return 1;  // All fields match
  endfunction

endclass
