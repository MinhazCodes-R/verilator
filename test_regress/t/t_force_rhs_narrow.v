// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 MinhazCodes-R
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t (
    input clk
);

  // Forced values of each storage size, smallest first
  logic a1;
  logic b1;
  logic c1;
  logic [14:0] d15;
  logic [30:0] e31;
  logic [62:0] f63;
  logic [94:0] g95;
  int cyc = 0;

  always @(posedge clk) begin
    cyc <= cyc + 1;
    a1 <= cyc[0];
    b1 <= cyc[0];
    c1 <= cyc[0];
    d15 <= 15'(cyc);
    e31 <= 31'(cyc);
    f63 <= 63'(cyc);
    g95 <= 95'(cyc);
    if (cyc == 2) begin
      force a1 = 1'b1;
      force b1 = 1'b0;
      force c1 = 1'b1;
      force d15 = 15'h1234;
      force e31 = 31'h12345678;
      force f63 = 63'h123456789abcdef0;
      force g95 = 95'h123456789abcdef011223344;
    end
    if (cyc == 4) begin
      `checkh(a1, 1'b1);
      `checkh(b1, 1'b0);
      `checkh(c1, 1'b1);
      `checkh(d15, 15'h1234);
      `checkh(e31, 31'h12345678);
      `checkh(f63, 63'h123456789abcdef0);
      `checkh(g95, 95'h123456789abcdef011223344);
      // Leave only a narrow part of a wide force active
      release g95[94:40];
    end
    if (cyc == 6) begin
      `checkh(g95[39:0], 40'hf011223344);
      `checkh(g95[94:40], 55'h0);
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end

endmodule
