// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// Size cast of an expression on a multi-dimensional packed array (IEEE 1800-2023 6.24.1)
module t;
  logic [3:0][7:0] arr;
  logic [4:0][4:0] grid;
  logic [1:0][2:0][7:0] cube;
  logic signed [3:0][7:0] sarr;
  int shift;

  initial begin
    arr = 32'h44332211;
    grid = 25'h0004100;
    cube = 48'h665544332211;
    sarr = 32'h80000000;
    shift = $c32("24");

    `checkh(8'(arr >> 8), 8'h22);
    `checkh(8'(arr >> 24), 8'h44);
    `checkh(8'(arr >> shift), 8'h44);
    `checkh(16'(arr >> 16), 16'h4433);
    `checkh(12'(arr >> 20), 12'h443);
    `checkh(9'(grid >> 7), 9'h082);
    `checkh(8'(cube >> 40), 8'h66);
    `checkh(32'(sarr >>> 28), 32'hfffffff8);

    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
