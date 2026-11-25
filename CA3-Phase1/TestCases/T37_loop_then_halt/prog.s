# T37 - the most common program shape: a counting loop whose closing branch is
#       immediately followed by HALT (= j <self>).
# Expected: $s0 = 0000000f (5+4+3+2+1), $t0 = 0
        addi  $t0,$zero,5
        addi  $s0,$zero,0
loop:   add   $s0,$s0,$t0
        addi  $t0,$t0,-1
        bne   $t0,$zero,loop
        halt
