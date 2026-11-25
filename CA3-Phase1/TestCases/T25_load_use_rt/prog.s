# T25 - load-use hazard on rt: LW immediately followed by an R-type that reads the loaded
#       register as rt (and as both rs and rt).
# data50.mem: M[4]=7, M[8]=0x17, M[12]=0x20
# Expected: $t0=7 $s0=7 $s1=11 $s2=22 | $t1=17 $s3=ffffffe9 $s4=44 $s5=55 | $t2=20 $s6=40 $s7=77 $a0=88
        lw    $t0,4($zero)       # 7
        add   $s0,$zero,$t0      # 7        <- dependent (rt)
        addi  $s1,$zero,0x11     #          <- first instruction after the dependent one
        addi  $s2,$zero,0x22
        nop 4
        lw    $t1,8($zero)       # 0x17
        sub   $s3,$zero,$t1      # -0x17    <- dependent (rt)
        addi  $s4,$zero,0x44
        addi  $s5,$zero,0x55
        nop 4
        lw    $t2,12($zero)      # 0x20
        add   $s6,$t2,$t2        # 0x40     <- dependent (rs and rt)
        addi  $s7,$zero,0x77
        addi  $a0,$zero,0x88
        nop 4
        halt
