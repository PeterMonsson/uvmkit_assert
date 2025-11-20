//-----------------------------------------------------------------------------
// uvm_object - Minimal UVM object stub for uvmkit_check
//-----------------------------------------------------------------------------
// This is a minimal implementation of uvm_object that provides just enough
// functionality for comparison checks. It is not a complete UVM implementation.
//-----------------------------------------------------------------------------

class uvm_object;

  // Object name
  protected string m_name;

  //-----------------------------------------------------------------------------
  // Constructor
  //-----------------------------------------------------------------------------
  function new(string name = "");
    m_name = name;
  endfunction

  //-----------------------------------------------------------------------------
  // get_name - Returns the instance name of the object
  //-----------------------------------------------------------------------------
  virtual function string get_name();
    return m_name;
  endfunction

  //-----------------------------------------------------------------------------
  // get_type_name - Returns the type identifier for this object
  // This should be overridden in derived classes to return the actual type name
  //-----------------------------------------------------------------------------
  virtual function string get_type_name();
    return "uvm_object";
  endfunction

  //-----------------------------------------------------------------------------
  // compare - Deep compares this object with rhs
  // Returns 1 if the objects match, 0 otherwise
  //-----------------------------------------------------------------------------
  virtual function bit compare(uvm_object rhs);
    // Handle null case
    if (rhs == null) begin
      return 0;
    end

    // If comparing against self, always equal
    if (this == rhs) begin
      return 1;
    end

    // Type names must match
    if (get_type_name() != rhs.get_type_name()) begin
      return 0;
    end

    // Call do_compare for field comparison
    return do_compare(rhs);
  endfunction

  //-----------------------------------------------------------------------------
  // do_compare - User-overridable comparison hook
  // Derived classes should override this to compare their specific fields
  // Base implementation returns 1 (objects are equal if types match)
  //-----------------------------------------------------------------------------
  virtual function bit do_compare(uvm_object rhs);
    // Base class has no fields to compare
    return 1;
  endfunction

endclass
