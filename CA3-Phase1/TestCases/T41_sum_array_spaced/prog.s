# T41 - exactly the same algorithm as T40, but written so that
#         * the instruction after LW does not use the loaded register,
#         * the loop branch is followed by a NOP (not by SW / HALT).
# Expected: $s0 = 00000135, $t0 = 00000028, M[400] = 00000135, M[0] unchanged
        addi  $t0,$zero,0        # pointer
        addi  $t1,$zero,40       # end pointer
        addi  $s0,$zero,0        # sum
loop:   lw    $t2,0($t0)
        addi  $t0,$t0,4          # independent of $t2
        add   $s0,$s0,$t2        # distance 2 from the load
        bne   $t0,$t1,loop
        nop
        sw    $s0,400($zero)
        halt
