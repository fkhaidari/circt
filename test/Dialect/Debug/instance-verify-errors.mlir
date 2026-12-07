// RUN: circt-opt %s --verify-diagnostics --split-input-file

func.func @EmptyModuleName() {
  // expected-error @+1 {{has an empty module name}}
  dbg.instance "a", ""
  return
}

// -----

func.func @ExtBadLanguage() {
  // expected-error @+1 {{ext key 'Chisel' is not a lowercase language name}}
  dbg.instance "a", "Alu" ext {Chisel = "{}"}
  return
}

// -----

func.func @ExtNotString() {
  // expected-error @+1 {{ext value of 'chisel' must be a string}}
  dbg.instance "a", "Alu" ext {chisel = 1 : i32}
  return
}
