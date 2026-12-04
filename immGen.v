// Immediate generator (Lab 11, extended for the course project)
// Project change: U-type immediates for LUI and AUIPC -> imm = {instr[31:12], 12'b0}
// Note: B and J immediates are produced WITHOUT their lowest 0 bit; branchAdder does << 1.
module immGen(
    input [31:0] instr,
    output reg [31:0] imm
);
    always @(*) begin
        case (instr[6:0])
            7'b0010011,                 // ADDI           (I-type)
            7'b0000011,                 // LW             (I-type)
            7'b1100111:                 // JALR           (I-type)
                imm = {{20{instr[31]}}, instr[31:20]};

            7'b0100011:                 // SW             (S-type)
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            7'b1100011:                 // BEQ/BNE/BLT/BGE (B-type): imm[12:1]
                imm = {{20{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8]};

            7'b1101111:                 // JAL            (J-type): imm[20:1]
                imm = {{12{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21]};

            7'b0110111,                 // LUI   (U-type) NEW
            7'b0010111:                 // AUIPC (U-type) NEW
                imm = {instr[31:12], 12'b0};

            default: imm = 32'b0;
        endcase
    end
endmodule
