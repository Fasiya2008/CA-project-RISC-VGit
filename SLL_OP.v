`timescale 1ns / 1ps
module SLL_OP(
    input wire[31:0] A,
    input wire[31:0] B,
    output wire[31:0] Y
    );
    assign Y = A << B[4:0];
endmodule
