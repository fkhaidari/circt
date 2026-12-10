// RUN: circt-opt --pass-pipeline='builtin.module(firrtl.circuit(firrtl-inliner{emit-debug-info=true}))' %s | FileCheck %s --check-prefix=INLINE
// RUN: circt-opt %s --lower-firrtl-to-hw | FileCheck %s --check-prefix=HW

firrtl.circuit "Top" {
  dbg.module @Alu.debuginfo typeName "Alu"
  firrtl.module @Top() {
    %alu = dbg.instance "alu" @Alu.debuginfo
    firrtl.instance u17 @Alu() scope %alu
    %here = dbg.current_scope
    firrtl.instance outlined @Alu() scope %here
    firrtl.instance plain @Alu()
  }
  firrtl.module private @Alu() attributes {annotations = [{class = "firrtl.passes.InlineAnnotation"}]} {
    %x = firrtl.constant 1 : !firrtl.uint<1>
    dbg.variable "x", %x : !firrtl.uint<1>
    %group = dbg.scope "group", "Group"
    dbg.variable "y", %x scope %group : !firrtl.uint<1>
  }
}

// INLINE: %[[ALU:.*]] = dbg.instance "alu" @Alu.debuginfo
// INLINE: dbg.variable "x", {{%.*}} scope %[[ALU]]
// INLINE: dbg.scope "group", "Group" scope %[[ALU]]
// INLINE: %[[HERE:.*]] = dbg.current_scope
// INLINE: dbg.variable "x", {{%.*}} scope %[[HERE]]
// INLINE: %[[PLAIN:.*]] = dbg.scope "plain", "Alu"
// INLINE: dbg.variable "x", {{%.*}} scope %[[PLAIN]]

// HW: %[[ALU:.*]] = dbg.instance "alu" @Alu
// HW: hw.instance "u17" @Alu() -> () scope %[[ALU]]
// HW: %[[HERE:.*]] = dbg.current_scope
// HW: hw.instance "outlined" @Alu() -> () scope %[[HERE]]
// HW: hw.instance "plain" @Alu() -> (){{$}}
