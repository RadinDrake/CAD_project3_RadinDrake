# T28 - the same loads as T24..T26, but the consumer is NOT adjacent to the LW
#       (one unrelated instruction or a NOP in between), so no stall is needed.
#       Checks MEM/WB forwarding of loaded data and the register-file bypass.
# Expected: $t0=7 $s0=7 $s1=11 $s2=22 | $t1=17 $s3=ffffffe9 $s4=44 | $t5=4e $s5=55
#           $t6=28 $t7=5a $s6=66 $s7=e ; M[400]=4e, M[412]=28
        addi  $a0,$zero,40
        sw    $a0,412($zero)
        nop 4
        lw    $t0,4($zero)       # 7
        addi  $s1,$zero,0x11     # unrelated
        add   $s0,$t0,$zero      # 7 (distance 2)
        addi  $s2,$zero,0x22
        nop 4
        lw    $t1,8($zero)       # 0x17
        nop
        sub   $s3,$zero,$t1      # distance 2, rt
        addi  $s4,$zero,0x44
        nop 4
        lw    $t5,24($zero)      # 0x4e
        addi  $s5,$zero,0x55     # unrelated
        sw    $t5,400($zero)     # distance 2 (store data)
        nop 4
        lw    $t6,412($zero)     # 40
        addi  $s6,$zero,0x66     # unrelated
        lw    $t7,0($t6)         # M[40] = 0x5a (base, distance 2)
        nop 4
        lw    $t8,4($zero)       # 7
        nop 2
        add   $s7,$t8,$t8        # distance 3 -> 0xe
        nop 4
        halt
