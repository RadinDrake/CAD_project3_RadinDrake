# T42 - integrated program without loads: first 12 Fibonacci numbers stored from M[600].
#       (heavy use of forwarding, a backward branch; the branch is followed by a NOP)
# Expected: M[600..644] = 0 1 1 2 3 5 8 d 15 22 37 59 ; $t0=90 $t1=e9 $t2=0 $t3=00000288
        addi  $t0,$zero,0        # F(n)
        addi  $t1,$zero,1        # F(n+1)
        addi  $t2,$zero,12       # counter
        addi  $t3,$zero,600      # pointer
loop:   sw    $t0,0($t3)
        add   $t4,$t0,$t1
        add   $t0,$t1,$zero
        add   $t1,$t4,$zero
        addi  $t3,$t3,4
        addi  $t2,$t2,-1
        bne   $t2,$zero,loop
        nop
        halt
