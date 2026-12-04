`timescale 1ns / 1ps

module BEQ_OP (
    input  wire [31:0] A,
    input  wire [31:0] B,
    output wire [31:0] Y,      
    output wire Equal    
);
    assign Y = A - B;
    assign Equal = (A == B);
endmodule
 
