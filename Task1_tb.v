`timescale 1ns/1ps
// Task 1: simulation of the Lab 10 countdown FSM on the integrated processor.
// Uses program_sim.mem = same program as program.mem but with a very short delay loop.
//   1. switches = 3  -> LEDs show 3, 2, 1, 0
//   2. switches = 5  -> LEDs 5, 4, ... then btnU is pressed -> LEDs cleared (RESET)
module Task1_tb;
    reg clk = 0, btnC = 1, btnU = 0;
    reg [15:0] sw = 16'd0;
    wire [15:0] led;
    integer errors = 0;

    TopLevelProcessor #(.PROGRAM("program_sim.mem"))
        dut(.clk(clk), .btnC(btnC), .btnU(btnU), .sw(sw), .led(led));

    always #5 clk = ~clk;                // 100 MHz board clock -> 1 MHz CPU clock

    always @(led) $display("%t  LEDs = %0d", $time, led);

    initial begin
        $timeformat(-6, 1, " us", 10);
        #5000 btnC = 0;                  // release reset
        #20000 sw = 16'd3;               // start a countdown from 3
        wait (led == 16'd3);
        sw = 16'd0;                      // switches back to 0 so it stays in IDLE afterwards
        wait (led == 16'd0);
        $display("countdown 3 -> 0 finished");

        #20000 sw = 16'd5;               // start from 5 ...
        wait (led == 16'd4);
        sw = 16'd0;
        #2000 btnU = 1;                  // ... and press btnU in the middle
        #20000 btnU = 0;
        if (led !== 16'd0) begin
            $display("FAIL: btnU did not clear the LEDs");
            errors = errors + 1;
        end else
            $display("btnU pressed during countdown -> LEDs cleared (RESET state)");
        $display("sp = %0d (expect 240)", dut.rf.regs[2]);
        if (dut.rf.regs[2] !== 32'd240) errors = errors + 1;
        if (errors == 0) $display("TASK 1 PASSED");
        else             $display("TASK 1: %0d error(s)", errors);
        $finish;
    end

    initial begin #3000000 $display("TIMEOUT"); $finish; end
endmodule
