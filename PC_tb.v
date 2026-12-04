module PC_tb;
    reg clk, reset, PCSrc;
    reg [31:0] instr;
    wire [31:0] PC, PCplus4, branchTarget, nextPC, imm;
    ProgramCounter pc   (clk, reset, nextPC, PC);
    pcAdder        add4 (PC, PCplus4);
    immGen         ig   (instr, imm);
    branchAdder    badd (PC, imm, branchTarget);
    mux2           m    (PCplus4, branchTarget, PCSrc, nextPC);
    always #5 clk = ~clk;
    initial begin
        clk = 0; reset = 1; PCSrc = 0;
        instr = 32'h00000463;          // beq x0,x0,+8
        #12 reset = 0;
        #30;                           // PC counts 0,4,8,12 (PCSrc = 0)
        PCSrc = 1;                     // take the branch: PC = PC + 8
        #10;
        PCSrc = 0; #20;                           // back to +4
        instr = 32'hFFF00093;  #10;    // addi x1,x0,-1  -> imm = FFFFFFFF
        instr = 32'h00A02223;  #10;    // sw x10,4(x0)   -> imm = 00000004
        instr = 32'hFE000EE3;  #10;    // beq x0,x0,-4   -> imm = FFFFFFFE (x2 = -4)
        instr = 32'h008000EF;  #10;    // jal x1,+8      -> imm = 00000004
        $finish;
    end
endmodule
