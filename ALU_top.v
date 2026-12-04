// ALU (Lab 6, extended for the course project)
// Project change: new SLT operation (ALUControl = 4'b1000) for BLT / BGE.
module ALU_top (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [3:0]  ALUControl,
    output reg  [31:0] ALUResult,
    output wire        Zero
);
    wire [31:0] and_y, or_y, xor_y, addsub_y, sll_y, srl_y, beq_y, slt_y;
    wire        sub_sel = (ALUControl == 4'b0001) || (ALUControl == 4'b0111); // SUB or BEQ

    AND_OP    u_and    (.A(A), .B(B), .Y(and_y));
    OR_OP     u_or     (.A(A), .B(B), .Y(or_y));
    XOR_OP    u_xor    (.A(A), .B(B), .Y(xor_y));
    ADDSUB_OP u_addsub (.A(A), .B(B), .add(~sub_sel), .Y(addsub_y));
    SLL_OP    u_sll    (.A(A), .B(B), .Y(sll_y));
    SRL_OP    u_srl    (.A(A), .B(B), .Y(srl_y));
    BEQ_OP    u_beq    (.A(A), .B(B), .Y(beq_y), .Equal());
    SLT_OP    u_slt    (.A(A), .B(B), .Y(slt_y));          // NEW

    always @(*) begin
        case (ALUControl)
            4'b0000: ALUResult = addsub_y; // ADD
            4'b0001: ALUResult = addsub_y; // SUB
            4'b0010: ALUResult = and_y;
            4'b0011: ALUResult = or_y;
            4'b0100: ALUResult = xor_y;
            4'b0101: ALUResult = sll_y;
            4'b0110: ALUResult = srl_y;
            4'b0111: ALUResult = addsub_y; // BEQ -> compare via Zero
            4'b1000: ALUResult = slt_y;    // SLT (NEW) -> BLT / BGE
            default: ALUResult = 32'b0;
        endcase
    end

    assign Zero = (ALUResult == 32'b0);
endmodule
