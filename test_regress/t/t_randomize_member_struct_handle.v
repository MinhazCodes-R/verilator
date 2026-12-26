// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 MinhazCodes-R
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// Objects held by a rand struct member, or a multidimensional array, are randomized

module t;

  class Leaf;
    rand bit [7:0] x;
    constraint c_x {x == 7;}
  endclass

  class Nested;
    rand bit [7:0] y;
    constraint c_y {y == 9;}
  endclass

  class Cell;
    rand bit [7:0] z;
    constraint c_z {z == 11;}
  endclass

  typedef struct {rand Nested n;} inner_t;
  typedef struct {
    rand Leaf h;
    rand inner_t in[2];
    Leaf fixed;
  } box_t;

  class Owner;
    rand box_t box;
    rand Cell cells[2][2];
    function new;
      box.h = new;
      box.fixed = new;
      foreach (box.in[i]) box.in[i].n = new;
      foreach (cells[i, j]) cells[i][j] = new;
    endfunction
  endclass

  initial begin
    Owner o;
    o = new;
    `checkd(o.randomize(), 1);
    `checkd(o.box.h.x, 7);
    `checkd(o.box.in[0].n.y, 9);
    `checkd(o.box.in[1].n.y, 9);
    // Not a rand member of the struct
    `checkd(o.box.fixed.x, 0);
    foreach (o.cells[i, j]) `checkd(o.cells[i][j].z, 11);
    $write("*-* All Finished *-*\n");
    $finish;
  end

endmodule
