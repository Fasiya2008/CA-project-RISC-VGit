# =====================================================================
# Assembly-level test of the new instructions (LUI, AUIPC, BLT, BGE)
# Run with TB/NewInstr_tb.v, which checks every register listed below.
# Each branch test writes 1 into a "should run" register and the skipped
# instruction would write 1 into a "should be skipped" register.
# =====================================================================

        lui   x5, 0x12345          # x5  = 0x12345000
        lui   x6, 0xFFFFF          # x6  = 0xFFFFF000 (upper bits set)
        auipc x7, 0                # x7  = 0x00000008 (PC of this instruction)
        auipc x8, 1                # x8  = 0x0000100C (PC + 0x1000)
        lui   x9, 0x10000          # LUI + ADDI building a full 32-bit constant
        addi  x9, x9, 0x234        # x9  = 0x10000234

        addi  x10, zero, -5        # x10 = -5
        addi  x11, zero, 3         # x11 =  3

        # BLT taken (signed: -5 < 3)
        blt   x10, x11, t1
        addi  x20, zero, 1         # must be SKIPPED   -> x20 = 0
t1:     addi  x21, zero, 1         # must run          -> x21 = 1

        # BLT not taken (3 < -5 is false; would be true if compared unsigned!)
        blt   x11, x10, t2
        addi  x22, zero, 1         # must run          -> x22 = 1
t2:
        # BLT not taken on equal values
        blt   x11, x11, t3
        addi  x23, zero, 1         # must run          -> x23 = 1
t3:
        # BGE taken (3 >= -5)
        bge   x11, x10, t4
        addi  x24, zero, 1         # must be SKIPPED   -> x24 = 0
t4:
        # BGE taken on equal values (3 >= 3)
        bge   x11, x11, t5
        addi  x25, zero, 1         # must be SKIPPED   -> x25 = 0
t5:
        # BGE not taken (-5 >= 3 is false)
        bge   x10, x11, t6
        addi  x26, zero, 1         # must run          -> x26 = 1
t6:
        # BLT backwards (loop): count x27 from 0 up to 4
        addi  x27, zero, 0
        addi  x28, zero, 4
loop:   addi  x27, x27, 1
        blt   x27, x28, loop       # x27 = 4 at the end

        # old instructions still work after LUI (checks the LUI latch fix)
        add   x29, x10, x11        # x29 = -2

done:   jal   zero, done
