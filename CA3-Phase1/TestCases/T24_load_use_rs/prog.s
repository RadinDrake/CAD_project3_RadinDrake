# T24 - load-use hazard: LW immediately followed by an instruction that reads the loaded
#       register as rs. One stall cycle is required, nothing else may change.
# data50.mem: M[4]=7, M[8]=0x17
# Expected: $t0=7 $s0=7 $s1=11 $s2=22 | $t1=17 $s3=18 $s4=44 $s5=55
        lw    $t0,4($zero)       # 7
        add   $s0,$t0,$zero      # 7   <- dependent instruction (rs)
        addi  $s1,$zero,0x11     #     <- first instruction after the dependent one
        addi  $s2,$zero,0x22
        nop 4
        lw    $t1,8($zero)       # 0x17
        addi  $s3,$t1,1          # 0x18 <- dependent instruction (rs, I-type)
        addi  $s4,$zero,0x44
        addi  $s5,$zero,0x55
        nop 4
        halt
