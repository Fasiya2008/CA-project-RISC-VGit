// Main control unit (Lab 9, extended for the course project)
// Project changes:
//   * LUI   (opcode 0110111) - new instruction
//   * AUIPC (opcode 0010111) - new instruction
//   * BLT/BGE use the existing B-type path (opcode 1100011); the comparison type is
//     chosen in ALUControl and the taken/not-taken decision in BranchControl
//   * The old 1-bit "LUI" output was replaced by a 2-bit ALUASrc select for the ALU's
//     A input. (The old LUI output was never cleared in the always block, so it was a
//     latch: once a LUI executed, every later instruction saw A = 0.)
//
// ALUASrc: 2'b00 -> A = rs1   (normal instructions)
//          2'b01 -> A = 0     (LUI:   result = 0  + (imm20 << 12))
//          2'b10 -> A = PC    (AUIPC: result = PC + (imm20 << 12))
module MainControl(
    input  [6:0] opcode,
    output reg RegWrite,
    output reg ALUSrc,
    output reg MemRead,
    output reg MemWrite,
    output reg MemtoReg,
    output reg Branch,
    output reg [1:0] ALUOp,
    output reg Jump,
    output reg JumpReg,
    output reg [1:0] ALUASrc
);
    always @(*) begin
        // defaults: every output is assigned on every path (no latches)
        RegWrite = 0;
        ALUSrc   = 0;
        MemRead  = 0;
        MemWrite = 0;
        MemtoReg = 0;
        Branch   = 0;
        ALUOp    = 2'b00;
        Jump     = 0;
        JumpReg  = 0;
        ALUASrc  = 2'b00;

        case (opcode)
            7'b0110011: begin   // R-type (ADD, SUB, SLL, SRL, AND, OR, XOR)
                RegWrite = 1;
                ALUOp    = 2'b10;
            end

            7'b0010011: begin   // ADDI
                RegWrite = 1;
                ALUSrc   = 1;
                ALUOp    = 2'b11;
            end

            7'b0000011: begin   // LW
                RegWrite = 1;
                ALUSrc   = 1;
                MemRead  = 1;
                MemtoReg = 1;
                ALUOp    = 2'b00;
            end

            7'b0100011: begin   // SW
                ALUSrc   = 1;
                MemWrite = 1;
                ALUOp    = 2'b00;
            end

            7'b1100011: begin   // BEQ / BNE / BLT / BGE
                Branch   = 1;
                ALUOp    = 2'b01;
            end

            7'b1101111: begin   // JAL
                RegWrite = 1;
                Jump     = 1;
                ALUOp    = 2'b00;
            end

            7'b1100111: begin   // JALR: aluResult = rs1 + imm
                RegWrite = 1;
                ALUSrc   = 1;
                JumpReg  = 1;
                ALUOp    = 2'b00;
            end

            7'b0110111: begin   // LUI (NEW): rd = 0 + U-imm
                RegWrite = 1;
                ALUSrc   = 1;       // B = U-type immediate from immGen
                ALUOp    = 2'b00;   // ADD
                ALUASrc  = 2'b01;   // A = 0
            end

            7'b0010111: begin   // AUIPC (NEW): rd = PC + U-imm
                RegWrite = 1;
                ALUSrc   = 1;       // B = U-type immediate from immGen
                ALUOp    = 2'b00;   // ADD
                ALUASrc  = 2'b10;   // A = PC
            end

            default: ;          // unknown opcode -> all control signals stay 0 (acts as NOP)
        endcase
    end
endmodule
