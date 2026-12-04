// ALU control (Lab 9, extended for the course project)
// Project change: for branches (ALUOp = 01) the ALU operation now depends on funct3:
//   BEQ (000) / BNE (001) -> SUB  (equal  <=> result == 0)
//   BLT (100) / BGE (101) -> SLT  (signed rs1 < rs2 <=> result == 1)   <- NEW
module ALUControl(
    input  [1:0] ALUOp,
    input  [2:0] funct3,
    input  [6:0] funct7,
    output reg [3:0] ALUControl
);
    localparam ADD = 4'b0000;
    localparam SUB = 4'b0001;
    localparam AND = 4'b0010;
    localparam OR  = 4'b0011;
    localparam XOR = 4'b0100;
    localparam SLL = 4'b0101;
    localparam SRL = 4'b0110;
    localparam SLT = 4'b1000;   // NEW: signed set-less-than

    always @(*) begin
        ALUControl = ADD;

        case (ALUOp)
            2'b00: ALUControl = ADD;            // LW, SW, JAL, JALR, LUI, AUIPC

            2'b01: begin                        // branches
                if (funct3[2])                  // BLT (100) / BGE (101)
                    ALUControl = SLT;
                else                            // BEQ (000) / BNE (001)
                    ALUControl = SUB;
            end

            2'b10: begin                        // R-type
                case (funct3)
                    3'b000: ALUControl = funct7[5] ? SUB : ADD;
                    3'b001: ALUControl = SLL;
                    3'b101: ALUControl = SRL;
                    3'b111: ALUControl = AND;
                    3'b110: ALUControl = OR;
                    3'b100: ALUControl = XOR;
                    default: ALUControl = ADD;
                endcase
            end

            2'b11: ALUControl = ADD;            // ADDI
        endcase
    end
endmodule
