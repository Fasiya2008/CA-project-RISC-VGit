`timescale 1ns / 1ps
// Course project - Single-cycle RV32I processor (top level, based on Lab 11)
//
// Supported: ADD SUB SLL SRL AND OR XOR, ADDI, LW, SW, BEQ, BNE, JAL, JALR
//            + NEW: LUI, AUIPC, BLT (and BGE, which shares the BLT hardware)
//
// Processor clock: 1 MHz (100 MHz board clock / 100), as required by the project.
//
// Memory map (LEDs and switches are reached ONLY through lw / sw):
//   0x0000_0000 - 0x0000_01FF : data memory (128 words, stack lives here)
//   0x....._200                : LEDs     (sw)   e.g. 0x200 or 0x1000_0200
//   0x....._300                : switches (lw)   e.g. 0x300 or 0x1000_0300
//   0x....._400                : btnU     (lw)   e.g. 0x400 or 0x1000_0400
//   (I/O is decoded from address bits [10:8], so the Lab 10 program's 0x200 and the
//    Task 2a program's LUI-based 0x1000_0200 both reach the LEDs.)

module TopLevelProcessor #(
    parameter PROGRAM = "task2a.mem"   // instruction memory file (program.mem for Task 1)
)(
    input         clk,      // 100 MHz board clock (W5)
    input         btnC,     // CPU reset (U18)
    input         btnU,     // the program's button, memory-mapped at 0x400 (T18)
    input  [15:0] sw,
    output [15:0] led
);
    // ---------- 1 MHz processor clock (100 MHz / 100) ----------
    // toggle every 50 board cycles -> period = 100 board cycles = 1 us
    reg [5:0] cnt = 6'd0;
    reg clk1m_raw = 1'b0;
    always @(posedge clk) begin
        if (cnt == 6'd49) begin
            cnt       <= 6'd0;
            clk1m_raw <= ~clk1m_raw;
        end else
            cnt <= cnt + 6'd1;
    end
    wire cpu_clk;
    BUFG clk1m_buf (.I(clk1m_raw), .O(cpu_clk));

    // ---------- buttons: 2-flop synchronizers ----------
    reg [1:0] rstSync = 2'b00;
    reg [1:0] btnSync = 2'b00;
    always @(posedge cpu_clk) begin
        rstSync <= {rstSync[0], btnC};
        btnSync <= {btnSync[0], btnU};
    end
    wire rst     = rstSync[1];
    wire userBtn = btnSync[1];

    // ---------- wires ----------
    wire [31:0] PC, PCplus4, branchTarget, jalrTarget, nextPC1, nextPC, instr;
    wire [31:0] imm, readData1, readData2, aluA, aluB, aluResult;
    wire [31:0] loadData, wbData1, writeBack;
    wire [3:0]  aluCtrl;
    wire [1:0]  ALUOp, ALUASrc;
    wire RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, Jump, JumpReg;
    wire zero, branchTaken;

    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];

    // ---------- PC part ----------
    wire PCSrc = branchTaken | Jump;                // taken branch or JAL -> PC + (imm << 1)
    assign jalrTarget = {aluResult[31:1], 1'b0};

    ProgramCounter pc_reg  (cpu_clk, rst, nextPC, PC);
    pcAdder        pc_add  (PC, PCplus4);
    branchAdder    br_add  (PC, imm, branchTarget);
    mux2           pc_mux1 (PCplus4, branchTarget, PCSrc, nextPC1);
    mux2           pc_mux2 (nextPC1, jalrTarget, JumpReg, nextPC);

    // ---------- instruction memory (Lab 10) ----------
    instructionMemory #(.MEM_FILE(PROGRAM)) imem (.instAddress(PC), .instruction(instr));

    // ---------- control (Lab 9 + project) ----------
    MainControl mc (.opcode(instr[6:0]), .RegWrite(RegWrite), .ALUSrc(ALUSrc),
                    .MemRead(MemRead), .MemWrite(MemWrite), .MemtoReg(MemtoReg),
                    .Branch(Branch), .ALUOp(ALUOp), .Jump(Jump), .JumpReg(JumpReg),
                    .ALUASrc(ALUASrc));
    ALUControl  ac (.ALUOp(ALUOp), .funct3(funct3), .funct7(funct7),
                    .ALUControl(aluCtrl));

    // ---------- register file (Lab 7) ----------
    RegisterFile rf (.clk(cpu_clk), .rst(rst), .WriteEnable(RegWrite),
                     .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]),
                     .WriteData(writeBack),
                     .ReadData1(readData1), .ReadData2(readData2));

    // ---------- immediate + ALU (Lab 6 + project) ----------
    immGen immg (instr, imm);

    // ALU input A select (NEW): rs1 / 0 (LUI) / PC (AUIPC)
    mux3   alu_muxA (.d0(readData1), .d1(32'b0), .d2(PC), .sel(ALUASrc), .y(aluA));
    // ALU input B select: rs2 / immediate
    mux2   alu_muxB (readData2, imm, ALUSrc, aluB);

    ALU_top alu (.A(aluA), .B(aluB), .ALUControl(aluCtrl),
                 .ALUResult(aluResult), .Zero(zero));

    // ---------- branch decision (NEW module: BEQ, BNE, BLT, BGE) ----------
    BranchControl bc (.Branch(Branch), .funct3(funct3), .Zero(zero),
                      .BranchTaken(branchTaken));

    // ---------- address decoding ----------
    wire isMem = (aluResult[31:9]  == 23'b0);    // 0x000 - 0x1FF data memory
    wire isLED = (aluResult[10:8]  == 3'b010);   // 0x200
    wire isSW  = (aluResult[10:8]  == 3'b011);   // 0x300
    wire isBTN = (aluResult[10:8]  == 3'b100);   // 0x400

    // ---------- data memory (Lab 8) ----------
    // word-addressed: byte address 0x000-0x1FF -> word 0-127 (address bits [8:2])
    wire [31:0] memData;
    DataMemory dmem (.clk(cpu_clk),
                     .MemWrite(MemWrite & isMem), .MemRead(MemRead & isMem),
                     .address({1'b0, aluResult[8:2]}),
                     .write_data(readData2), .read_data(memData));

    // ---------- LEDs (memory-mapped output register) ----------
    reg [15:0] ledReg = 16'b0;
    always @(posedge cpu_clk) begin
        if (rst)                             ledReg <= 16'b0;
        else if (MemWrite & isLED & ~isMem)  ledReg <= readData2[15:0];
    end
    assign led = ledReg;

    // ---------- what a load returns (memory or memory-mapped input) ----------
    assign loadData = isMem ? memData :
                      isSW  ? {16'b0, sw} :
                      isBTN ? {31'b0, userBtn} : 32'b0;

    // ---------- write back ----------
    mux2 wb1 (aluResult, loadData, MemtoReg, wbData1);
    mux2 wb2 (wbData1, PCplus4, Jump | JumpReg, writeBack);   // JAL/JALR save PC+4
endmodule
