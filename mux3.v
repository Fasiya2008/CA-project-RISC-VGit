// NEW (course project): 3-input mux, used for the ALU A-input select
// sel = 00 -> d0 (rs1), 01 -> d1 (zero, for LUI), 10 -> d2 (PC, for AUIPC)
module mux3 #(parameter WIDTH = 32) (
    input  wire [WIDTH-1:0] d0,
    input  wire [WIDTH-1:0] d1,
    input  wire [WIDTH-1:0] d2,
    input  wire [1:0]       sel,
    output wire [WIDTH-1:0] y
);
    assign y = (sel == 2'b10) ? d2 :
               (sel == 2'b01) ? d1 : d0;
endmodule
