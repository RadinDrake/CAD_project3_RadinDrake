# T26 - load-use hazard where the dependent instruction is a memory instruction:
#       LW -> SW (store data), LW -> SW (base), LW -> LW (pointer chasing).
# data50.mem: M[24]=0x4e, M[40]=0x5a, M[160]=0x46 ; the program first writes M[412]=40.
# Expected regs: $t5=4e $s0=11 | $t6=28 $s1=22 | $t7=28 $t8=5a $s2=33 $s3=44
# Expected mem : M[400]=4e, M[412]=28, M[452]=00000123
        addi  $t0,$zero,40
        addi  $t1,$zero,0x123
        sw    $t0,412($zero)     # M[412] = 40
        nop 4
        lw    $t5,24($zero)      # 0x4e
        sw    $t5,400($zero)     # M[400] = 0x4e   <- dependent (store data)
        addi  $s0,$zero,0x11     #                 <- first instruction after the dependent one
        nop 4
        lw    $t6,412($zero)     # 40
        sw    $t1,412($t6)       # M[452] = 0x123  <- dependent (base)
        addi  $s1,$zero,0x22
        nop 4
        lw    $t7,412($zero)     # 40
        lw    $t8,0($t7)         # M[40] = 0x5a    <- dependent (base of a load)
        addi  $s2,$zero,0x33
        addi  $s3,$zero,0x44
        nop 4
        halt
