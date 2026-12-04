# =====================================================================
# Task 1 - Lab 10 FSM program: countdown timer on the LEDs
# =====================================================================
# Behaviour (FSM):
#   IDLE      : LEDs off, wait until the switches are non-zero
#   LOAD      : show the switch value N on the LEDs
#   COUNTDOWN : every ~1 s, N = N - 1 and show it; at 0 go back to IDLE
#   RESET     : pressing btnU during the countdown clears the LEDs -> IDLE
#
# Memory-mapped I/O (only lw/sw are used to reach the board):
#   0x200 LEDs (write), 0x300 switches (read), 0x400 btnU (read)
#
# Change from Lab 10: the processor clock is now 1 MHz, so the delay loop
# counts were changed (OUTER 1000 -> 250) to keep roughly 1 s per step.
# The delay is done purely in software (assembly loop), no hardware timer.
#   one inner iteration = 4 instructions = 4 us
#   delay = OUTER * INNER * 4 us = 250 * 1000 * 4 us = ~1.0 s
# =====================================================================

.ifdef SIM
    .equ OUTER, 2          # short delay for simulation only
    .equ INNER, 3
.else
    .equ OUTER, 250
    .equ INNER, 1000
.endif

        addi sp, zero, 240         # stack pointer (top of the stack area)
        addi s1, zero, 512         # s1 = 0x200 LED address
        addi s2, zero, 768         # s2 = 0x300 switch address
        addi s3, zero, 1024        # s3 = 0x400 button address
        sw   zero, 0(s1)           # LEDs off

idle:   lw   t0, 0(s2)             # IDLE: read switches
        beq  t0, zero, idle        # wait for a non-zero value
        sw   t0, 0(s1)             # LOAD: show N on the LEDs
        addi a0, t0, 0             # a0 = N (argument)
        jal  ra, countdown         # COUNTDOWN
        jal  zero, idle            # back to IDLE

# ---------------------------------------------------------------------
# countdown(a0 = N): counts N down to 0 on the LEDs, ~1 s per step.
# Uses the stack to save ra and s0 (it calls delay, which overwrites ra).
# ---------------------------------------------------------------------
countdown:
        addi sp, sp, -8            # push
        sw   ra, 4(sp)
        sw   s0, 0(sp)
        addi s0, a0, 0             # s0 = current count
cd_loop:
        beq  s0, zero, cd_done     # reached 0 -> finished
        jal  ra, delay             # wait ~1 s (returns a0 = 1 if btnU pressed)
        bne  a0, zero, cd_reset
        addi s0, s0, -1            # count - 1
        sw   s0, 0(s1)             # show it
        jal  zero, cd_loop
cd_reset:
        sw   zero, 0(s1)           # RESET: clear the LEDs
cd_done:
        lw   s0, 0(sp)             # pop
        lw   ra, 4(sp)
        addi sp, sp, 8
        jalr zero, 0(ra)           # return

# ---------------------------------------------------------------------
# delay(): software delay loop, also polls btnU.
# returns a0 = 0 after the full delay, a0 = 1 as soon as btnU is pressed
# ---------------------------------------------------------------------
delay:
        addi t0, zero, OUTER
d_outer:
        addi t2, zero, INNER
d_inner:
        lw   t1, 0(s3)             # read button
        bne  t1, zero, d_pressed
        addi t2, t2, -1
        bne  t2, zero, d_inner
        addi t0, t0, -1
        bne  t0, zero, d_outer
        addi a0, zero, 0
        jalr zero, 0(ra)
d_pressed:
        addi a0, zero, 1
        jalr zero, 0(ra)
