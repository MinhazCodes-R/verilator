// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 MinhazCodes-R
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// Constant functions assigning a bit or part select of an element or member

module t;

  typedef bit [6:0] rows_t[1:0];
  // verilator lint_off ASCRANGE
  typedef bit [1:4][6:0] words_t[3:5][2];
  // verilator lint_on ASCRANGE
  typedef struct {
    bit [14:0] vec;
    bit [6:0] arr[3];
  } st_t;

  function automatic rows_t make_rows();
    make_rows[0] = 7'h10;
    make_rows[1] = 7'h20;
    make_rows[0][0] = 1'b1;
    make_rows[1][6:5] = 2'b10;
  endfunction

  // Elements not assigned as a whole, nested packed selects, and out of range indices
  function automatic words_t make_words(input int base);
    for (int i = 3; i <= 5; ++i) begin
      make_words[i][0][1] = 7'(base + i);
      make_words[i][1][4][3:1] = 3'(i);
    end
    // verilator lint_off SELRANGE
    make_words[6][0][1] = '1;
    // verilator lint_on SELRANGE
  endfunction

  function automatic st_t make_st();
    make_st.vec[14:8] = 7'h55;
    make_st.vec[0] = 1'b1;
    make_st.arr[1][5-:3] = 3'b111;
    // Value read from the element being assigned
    make_st.arr[1][1:0] = make_st.arr[1][5:4];
  endfunction

  localparam rows_t ROWS = make_rows();
  localparam words_t WORDS = make_words(32);
  localparam st_t ST = make_st();

  initial begin
    `checkh(ROWS[0], 7'h11);
    `checkh(ROWS[1], 7'h40);
    `checkh(WORDS[3][0], {7'd35, 21'd0});
    `checkh(WORDS[4][0], {7'd36, 21'd0});
    `checkh(WORDS[5][0], {7'd37, 21'd0});
    `checkh(WORDS[3][1], 28'h6);
    `checkh(WORDS[5][1], 28'ha);
    `checkh(ST.vec, 15'h5501);
    `checkh(ST.arr[0], 7'h0);
    `checkh(ST.arr[1], 7'h3b);
    $write("*-* All Finished *-*\n");
    $finish;
  end

endmodule
