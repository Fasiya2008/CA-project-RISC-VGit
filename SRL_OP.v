`timescale 1ns / 1ps
module SRL_OP (
    input  wire [31:0] A,
    input  wire [31:0] B,   // shift amount taken from B[4:0]
    output wire [31:0] Y
);
    assign Y = A >> B[4:0];
endmodule
 