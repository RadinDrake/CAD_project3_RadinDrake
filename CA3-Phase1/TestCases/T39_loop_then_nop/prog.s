# T39 - control test for T37 / T38: the same loop, but one NOP separates the closing
#       branch from the SW and from HALT.
# Expected: $s0 = 0000000f, $t0 = 0, M[8] = 0000000f, M[0] unchanged (00000022), $s2 = 00000022
        addi  $t0,$zero,5
        addi  $s0,$zero,0
loop:   add   $s0,$s0,$t0
        addi  $t0,$t0,-1
        bne   $t0,$zero,loop
        nop                      # the only difference with T37 / T38
        sw    $s0,8($zero)       # M[8] = 15
        nop
        lw    $s2,0($zero)       # M[0] must still be 0x22
        nop 4
        halt
