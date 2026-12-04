`timescale 1ns/1ps
// Task 2a: simulation of the Fibonacci program (stack + LUI, AUIPC, BLT, BGE).
// Uses task2a_sim.mem = same program as task2a.mem but with a very short delay loop.
// Prints every new LED value and checks the sequence, then checks the stack pointer.
module Task2a_tb;
    reg clk = 0, btnC = 1, btnU = 0;
    reg [15:0] sw = 16'd0;
    wire [15:0] led;

    TopLevelProcessor #(.PROGRAM("task2a_sim.mem"))
        dut(.clk(clk), .btnC(btnC), .btnU(btnU), .sw(sw), .led(led));

    always #5 clk = ~clk;                // 100 MHz board clock -> 1 MHz CPU clock

    // every value written to the LEDs (also repeated values, e.g. F(1) = F(2) = 1)
    reg [15:0] seen [0:63];
    integer n = 0, i, errors = 0;
    always @(posedge dut.cpu_clk)
        if (dut.MemWrite & dut.isLED & ~dut.rst) begin
            seen[n] = dut.readData2[15:0];
            $display("%t  LEDs <= 0x%04h (%0d)", $time, dut.readData2[15:0], dut.readData2[15:0]);
            n = n + 1;
        end

    // expected: 0x1000 (LUI), 0x0020 (AUIPC), 0 (restart clears LEDs), then F(0..9)
    reg [15:0] expect_v [0:12];
    initial begin
        expect_v[0]=16'h1000; expect_v[1]=16'h0020; expect_v[2]=16'h0000;
        expect_v[3]=0;  expect_v[4]=1;  expect_v[5]=1;  expect_v[6]=2;  expect_v[7]=3;
        expect_v[8]=5;  expect_v[9]=8;  expect_v[10]=13; expect_v[11]=21; expect_v[12]=34;
    end

    initial begin
        $timeformat(-6, 1, " us", 10);
        #5000 btnC = 0;                  // release reset
        #200000 sw = 16'd10;             // set switches to N = 10 after the self-test
        #800000;                         // let it finish (~0.8 ms simulated)

        $display("---- checks ----");
        $display("s1 (LED address) = 0x%08h (expect 0x10000200, made with LUI)", dut.rf.regs[9]);
        if (dut.rf.regs[9] !== 32'h10000200) errors = errors + 1;
        for (i = 0; i < 13; i = i + 1)
            if (seen[i] !== expect_v[i]) begin
                $display("FAIL LED write %0d = %0d, expected %0d", i, seen[i], expect_v[i]);
                errors = errors + 1;
            end
        if (n != 13) begin $display("FAIL: %0d LED writes, expected 13", n); errors = errors + 1; end
        $display("sp = %0d (expect 256: every push has a matching pop)", dut.rf.regs[2]);
        if (dut.rf.regs[2] !== 32'd256) errors = errors + 1;
        $display("LEDs now = %0d (expect 34 = F(9), held)", led);
        if (led !== 16'd34) errors = errors + 1;
        if (errors == 0) $display("TASK 2a PASSED");
        else             $display("TASK 2a: %0d error(s)", errors);
        $finish;
    end

    // show the stack being used: print the saved return address when show() pushes it
    always @(posedge dut.cpu_clk)
        if (dut.MemWrite & dut.isMem & (dut.aluResult[8:0] == 9'h0FC) & (n == 4))
            $display("%t  stack push: mem[0xFC] <= ra = 0x%08h, sp = %0d",
                     $time, dut.readData2, dut.aluResult - 4);
endmodule
