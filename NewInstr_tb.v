`timescale 1ns/1ps
// Assembly-level verification of the new instructions LUI, AUIPC, BLT, BGE.
// Runs Assembly/instr_test.s (instr_test.mem) on the full processor and checks registers.
// Add instr_test.mem to the project (Simulation Sources) before running.
module NewInstr_tb;
    reg clk = 0, btnC = 1, btnU = 0;
    reg [15:0] sw = 16'd0;
    wire [15:0] led;
    integer errors = 0;

    TopLevelProcessor #(.PROGRAM("instr_test.mem"))
        dut(.clk(clk), .btnC(btnC), .btnU(btnU), .sw(sw), .led(led));

    always #5 clk = ~clk;                // 100 MHz board clock -> 1 MHz CPU clock

    task check(input [4:0] r, input [31:0] expected, input [8*40-1:0] what);
        begin
            if (dut.rf.regs[r] === expected)
                $display("PASS  x%0d = 0x%08h   %0s", r, dut.rf.regs[r], what);
            else begin
                $display("FAIL  x%0d = 0x%08h, expected 0x%08h   %0s",
                         r, dut.rf.regs[r], expected, what);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        #5000 btnC = 0;                  // release reset (a few CPU cycles)
        #100000;                         // 100 CPU cycles, the program needs ~35
        check(5,  32'h12345000, "lui   x5, 0x12345");
        check(6,  32'hFFFFF000, "lui   x6, 0xFFFFF");
        check(7,  32'h00000008, "auipc x7, 0   (PC = 0x8)");
        check(8,  32'h0000100C, "auipc x8, 1   (PC = 0xC)");
        check(9,  32'h10000234, "lui + addi 32-bit constant");
        check(20, 32'd0,        "blt -5 < 3   taken -> skipped");
        check(21, 32'd1,        "blt target reached");
        check(22, 32'd1,        "blt 3 < -5   not taken (signed)");
        check(23, 32'd1,        "blt 3 < 3    not taken");
        check(24, 32'd0,        "bge 3 >= -5  taken -> skipped");
        check(25, 32'd0,        "bge 3 >= 3   taken -> skipped");
        check(26, 32'd1,        "bge -5 >= 3  not taken");
        check(27, 32'd4,        "blt backwards loop ran 4 times");
        check(29, 32'hFFFFFFFE, "add after lui still works (-2)");
        if (errors == 0) $display("ALL NEW-INSTRUCTION TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
