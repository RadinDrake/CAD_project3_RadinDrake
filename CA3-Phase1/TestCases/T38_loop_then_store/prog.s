# T38 - the sample program (T00) with one change: the sum is stored in M[8] instead of M[0].
# Expected: $s0 = 0000000f, M[8] = 0000000f, M[0] unchanged (00000022), $s1 = 7, $s2 = 00000022
        addi  $t0,$zero,5
        addi  $s0,$zero,0
loop:   add   $s0,$s0,$t0
        addi  $t0,$t0,-1
        bne   $t0,$zero,loop
        sw    $s0,8($zero)       # M[8] = 15
        lw    $s1,4($zero)       # 7
        nop
        lw    $s2,0($zero)       # M[0] must still be 0x22
        nop 4
        halt
