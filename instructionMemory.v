`timescale 1ns / 1ps
// Instruction memory (Lab 10)
// Project changes: the program file is now a parameter (task2a.mem / program.mem / ...)
// and the memory is 512 bytes (128 instructions). The .mem file has one BYTE per line,
// little-endian (lowest byte of each instruction first).
module instructionMemory #(
    parameter OPERAND_LENGTH = 31,
    parameter MEM_FILE = "task2a.mem"
)(
    input  [OPERAND_LENGTH:0] instAddress,   // the PC
    output reg [31:0] instruction            // the 32-bit instruction
);

    reg [7:0] memory [0:511];                // 512 bytes of instruction memory
    integer i;
    initial begin
        for (i = 0; i < 512; i = i + 1)
            memory[i] = 8'h00;               // clear everything first
        $readmemh(MEM_FILE, memory);         // one byte per line
    end

    wire [8:0] a = instAddress[8:0];
    always @(*) begin
        instruction = {memory[a + 9'd3],
                       memory[a + 9'd2],
                       memory[a + 9'd1],
                       memory[a]};
    end

endmodule
