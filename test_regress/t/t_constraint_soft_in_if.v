// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// 'soft' and 'dist' under a constraint 'if' remain soft (IEEE 1800-2023 18.5.13)
class Soft;
  rand bit c;
  rand bit d;
  rand int x;
  rand int y;
  rand int w[4];
  constraint c_hard {x inside {[1 : 3]};}
  constraint c_soft {
    if (c) {
      soft x == 5;
      if (d) {soft y == 7;}
      else {soft y == 8;}
    }
    else {
      soft x == 2;
      y == 9;
    }
  }
  constraint c_each {
    foreach (w[i]) {
      w[i] inside {[1 : 3]};
      if (i < 2) {soft w[i] == 9;}
      else {soft w[i] == 2;}
    }
  }
endclass

class Dist;
  rand bit c;
  rand int x;
  constraint c_dist {
    if (c) {x dist {0 := 100, [4 : 12] :/ 1};}
  }
  constraint c_hard {
    x inside {[1 : 12]};
  }
endclass

// Declaration order still gives the priority, and a knob 'dist' under 'if' stays soft
class Order;
  rand bit c;
  rand int x;
  rand int y;
  rand int w[4];
  int n = 2;
  constraint c_c {c == 1;}
  constraint c_x {
    soft x == 1;
    if (c) {soft x == 2;}
  }
  constraint c_y {
    if (c) {soft y == 2;}
    soft y == 3;
  }
  constraint c_w {
    foreach (w[i]) {
      if (i < n) {w[i] dist {0 := 100, [4 : 12] :/ 1};}
      w[i] inside {[1 : 12]};
    }
  }
endclass

module t;
  initial begin
    automatic Soft s = new;
    automatic Dist d = new;
    automatic Order o = new;
    repeat (20) begin
      `checkd(s.randomize(), 1);
      `checkd(s.x inside {[1 : 3]}, 1);
      if (s.c) `checkd(s.y, s.d ? 7 : 8);
      if (!s.c) `checkd(s.x, 2);
      if (!s.c) `checkd(s.y, 9);
      `checkd(s.w[2], 2);
      `checkd(s.w[3], 2);
      // Soft constraints that are not contradicted still hold
      `checkd(s.randomize() with {c == 1; d == 0;}, 1);
      `checkd(s.y, 8);
      `checkd(d.randomize() with {c == 1;}, 1);
      `checkd(d.x inside {[4 : 12]}, 1);
      `checkd(o.randomize(), 1);
      `checkd(o.x, 2);
      `checkd(o.y, 3);
      `checkd(o.w[0] inside {[4 : 12]}, 1);
      `checkd(o.w[1] inside {[4 : 12]}, 1);
      // Inline constraints
      `checkd(o.randomize() with {if (c) {soft x == 4;}}, 1);
      `checkd(o.x, 4);
      `checkd(o.randomize() with {if (c) {soft x == 4;} x == 6;}, 1);
      `checkd(o.x, 6);
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
