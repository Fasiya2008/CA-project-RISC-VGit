`timescale 1ns / 1ps
// NEW (course project): signed set-less-than, used by BLT and BGE.
// Y = 1 if A < B (both treated as signed 2's complement numbers), else 0.
module SLT_OP(
    input  wire [31:0] A,
    input  wire [31:0] B,
    output wire [31:0] Y
);
    assign Y = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
endmodule
