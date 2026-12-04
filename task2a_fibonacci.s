# =====================================================================
# Task 2a/2b - Fibonacci series on the LEDs, using the stack and the
#              three new instructions: LUI, AUIPC, BLT (+ BGE)
# =====================================================================
# What the board shows:
#   1. LEDs = 0x1000  for ~0.5 s   -> result of  lui   t0, 0x1
#   2. LEDs = 0x0020  for ~0.5 s   -> result of  auipc t0, 0   (its own address)
#   3. LEDs off, waits for the switches to be set to N (N > 0)
#   4. Shows F(0), F(1), ..., F(N-1) = 0, 1, 1, 2, 3, 5, 8, ... ~0.5 s each
#      (N is limited to 25 so that F(24) = 46368 still fits on 16 LEDs)
#   5. The last number stays on; press btnU to start again from step 3
#
# Where the new instructions are used:
#   LUI   - builds the I/O base address 0x1000_0000, and the 0x1000 test value
#   AUIPC - reads the current PC into a register (test value on the LEDs)
#   BLT   - limits N to 25   (if N < 25 keep it)
#   BGE   - ends the Fibonacci loop (if i >= N stop)
#
# Stack: "show" saves ra and s0 on the stack because it calls "delay",
#        which overwrites ra (nested call). sp starts at 256 (0x100).
#
# Delay: done in software. one inner iteration = 2 instructions = 2 us at 1 MHz
#        delay = OUTER * INNER * 2 us = 250 * 1000 * 2 us = ~0.5 s
# =====================================================================

.ifdef SIM
    .equ OUTER, 2          # short delay for simulation only
    .equ INNER, 2
.else
    .equ OUTER, 250
    .equ INNER, 1000
.endif

        addi sp, zero, 256         # stack pointer = 0x100 (data memory)
        lui  s1, 0x10000           # LUI:  s1 = 0x1000_0000  (I/O base)
        addi s2, s1, 0x300         # s2 = 0x1000_0300 switches
        addi s3, s1, 0x400         # s3 = 0x1000_0400 btnU
        addi s1, s1, 0x200         # s1 = 0x1000_0200 LEDs

# ---- show the new instructions working ----
        lui  t0, 0x1               # LUI:   t0 = 0x0000_1000
        sw   t0, 0(s1)             # LEDs = 0x1000
        jal  ra, delay
pc_test:
        auipc t0, 0                # AUIPC: t0 = PC of this instruction (0x20)
        sw   t0, 0(s1)             # LEDs = 0x0020
        jal  ra, delay

# ---- read N from the switches ----
restart:
        sw   zero, 0(s1)           # LEDs off
read_n: lw   s4, 0(s2)             # s4 = N = switches
        beq  s4, zero, read_n      # wait until N > 0
        addi t0, zero, 25
        blt  s4, t0, n_ok          # BLT: if N < 25, N is fine
        addi s4, zero, 25          #      else N = 25
n_ok:
        addi s5, zero, 0           # i = 0
        addi s6, zero, 0           # a = F(0) = 0
        addi s7, zero, 1           # b = F(1) = 1

# ---- Fibonacci loop ----
fib_loop:
        bge  s5, s4, fib_done      # BGE: if i >= N, stop
        addi a0, s6, 0             # a0 = F(i)
        jal  ra, show              # show F(i) on the LEDs for ~0.5 s
        add  t0, s6, s7            # next = a + b
        addi s6, s7, 0             # a = b
        addi s7, t0, 0             # b = next
        addi s5, s5, 1             # i = i + 1
        jal  zero, fib_loop

fib_done:
        lw   t1, 0(s3)             # wait for btnU
        beq  t1, zero, fib_done
        jal  zero, restart

# ---------------------------------------------------------------------
# show(a0 = value): put the value on the LEDs and wait ~0.5 s.
# Calls delay, so ra must be saved on the stack first.
# ---------------------------------------------------------------------
show:
        addi sp, sp, -8            # push ra and s0
        sw   ra, 4(sp)
        sw   s0, 0(sp)
        addi s0, a0, 0
        sw   s0, 0(s1)             # LEDs = value
        jal  ra, delay             # nested call (overwrites ra)
        lw   s0, 0(sp)             # pop s0 and ra
        lw   ra, 4(sp)
        addi sp, sp, 8
        jalr zero, 0(ra)           # return to the caller

# ---------------------------------------------------------------------
# delay(): software delay loop (~0.5 s at 1 MHz). Uses t0 and t2.
# ---------------------------------------------------------------------
delay:
        addi t0, zero, OUTER
d_outer:
        addi t2, zero, INNER
d_inner:
        addi t2, t2, -1
        bne  t2, zero, d_inner
        addi t0, t0, -1
        bne  t0, zero, d_outer
        jalr zero, 0(ra)
