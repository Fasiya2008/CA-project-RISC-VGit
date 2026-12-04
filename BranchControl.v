`timescale 1ns / 1ps
// NEW (course project): branch decision logic, moved out of the top module.
// The ALU does the comparison (SUB for BEQ/BNE, SLT for BLT/BGE); this module only
// looks at the ALU's Zero flag and funct3 to decide whether the branch is taken.
//
//   funct3  instr  ALU op  taken when
//   000     BEQ    SUB     Zero = 1   (rs1 - rs2 == 0)
//   001     BNE    SUB     Zero = 0
//   100     BLT    SLT     Zero = 0   (SLT result = 1  -> rs1 <  rs2)   NEW
//   101     BGE    SLT     Zero = 1   (SLT result = 0  -> rs1 >= rs2)   NEW
module BranchControl(
    input        Branch,      // from MainControl: this is a B-type instruction
    input  [2:0] funct3,
    input        Zero,        // from the ALU
    output reg   BranchTaken
);
    always @(*) begin
        if (!Branch)
            BranchTaken = 1'b0;
        else begin
            case (funct3)
                3'b000:  BranchTaken =  Zero;   // BEQ
                3'b001:  BranchTaken = ~Zero;   // BNE
                3'b100:  BranchTaken = ~Zero;   // BLT
                3'b101:  BranchTaken =  Zero;   // BGE
                default: BranchTaken = 1'b0;    // BLTU/BGEU not implemented
            endcase
        end
    end
endmodule
