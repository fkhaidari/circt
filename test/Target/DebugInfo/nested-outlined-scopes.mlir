// RUN: circt-translate %s --emit-uhdi --uhdi-indent=0 | FileCheck %s

hw.hierpath private @tap [@Middle::@signal]
hw.module private @Inner() {
  %reference = sv.xmr.ref @tap : !hw.inout<i8>
  %value = sv.read_inout %reference : !hw.inout<i8>
  %nested = dbg.scope "local", "Block"
  dbg.variable "x", %value scope %nested : i8
}
hw.module private @Middle(in %signal : i8 {hw.exportPort = #hw<innerSym@signal>}) {
  %here = dbg.current_scope
  hw.instance "inner" @Inner() -> () scope %here
}
hw.module @Top(in %a: i8) {
  %here = dbg.current_scope
  hw.instance "first" @Middle(signal: %a: i8) -> () scope %here
}
// A plain dbg.scope without a dbg.moduleinfo or scoped instance is a
// transparent lexical scope: "x" is bound in the enclosing "Top" scope and no
// separate "Block" scope is emitted.
// CHECK: "original":"Top","generated":"Top","vars":{"x":"first.signal"}
// CHECK-NOT: "Block"
