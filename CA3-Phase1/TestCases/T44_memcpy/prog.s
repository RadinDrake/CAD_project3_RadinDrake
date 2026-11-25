# T44 - integrated program: copy 8 words from M[0..28] to M[600..628] (LW followed by SW).
# Expected: M[600..628] = 22 07 17 20 05 3e 4e 01 ; $t0 = 00000020
        addi  $t0,$zero,0        # index
        addi  $t1,$zero,32       # end
loop:   lw    $t2,0($t0)
        sw    $t2,600($t0)       # stores the value that was just loaded
        addi  $t0,$t0,4
        bne   $t0,$t1,loop
        nop
        halt
