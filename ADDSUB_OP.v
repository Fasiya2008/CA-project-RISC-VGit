`timescale 1ns / 1ps

module ADDSUB_OP(
    input wire[31:0] A,
    input wire[31:0] B,
    input wire add,
    output wire[31:0]Y
    );
    assign Y= add? (A+B) : (A-B);
endmodule
