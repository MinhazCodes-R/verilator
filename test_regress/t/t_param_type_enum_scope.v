// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 MinhazCodes-R
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// Enums that are declared alike in different modules are different types

module sub #(
    parameter type T = logic [9:0]
) (
    input T i,
    output T o
);
  assign o = i;
endmodule

module fsm #(
    parameter W = 1
) (
    input int cyc
);
  typedef enum logic [9:0] {
    IDLE = 1,
    BUSY = 2
  } state_t;
  state_t i;
  state_t o;
  assign i = cyc[0] ? BUSY : IDLE;
  sub #(.T(state_t)) u_sub (
      .i(i),
      .o(o)
  );
  always_comb if (cyc > 0) `checkd(o, i);
endmodule

module other (
    input int cyc
);
  typedef enum logic [9:0] {
    IDLE = 1,
    BUSY = 2
  } state_t;
  state_t i;
  state_t o;
  assign i = cyc[0] ? IDLE : BUSY;
  sub #(.T(state_t)) u_sub (
      .i(i),
      .o(o)
  );
  always_comb if (cyc > 0) `checkd(o, i);
endmodule

module wrap #(
    parameter W = 1
) (
    input int cyc
);
  fsm #(.W(W)) u_fsm (.cyc(cyc));
endmodule

module t (
    input clk
);
  int cyc = 0;

  wrap u_wrap1 (.cyc(cyc));
  wrap #(.W(24)) u_wrap24 (.cyc(cyc));
  other u_other (.cyc(cyc));

  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (cyc == 5) begin
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end
endmodule
