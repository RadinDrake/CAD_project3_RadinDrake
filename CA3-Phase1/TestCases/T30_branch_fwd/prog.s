# T30 - branch operands produced by an ALU instruction at distance 1 / 2 / 3 (rs and rt),
#       taken and not taken. No loads, no jumps and no stores near the branches.
# Expected: $s0=1 $s1=1 $s2=111 $s3=1 $s4=1 $s5=111 $s6=1 $s7=111
        addi  $t0,$zero,5
        nop 4
        addi  $t1,$zero,5        # distance 1, rt
        beq   $t0,$t1,A1         # taken
        addi  $s0,$zero,0xbad
        addi  $s0,$s0,0x100
A1:     addi  $s0,$s0,1          # 1
        nop 4
        addi  $t2,$zero,5        # distance 1, rs
        beq   $t2,$t0,A2         # taken
        addi  $s1,$zero,0xbad
        addi  $s1,$s1,0x100
A2:     addi  $s1,$s1,1          # 1
        nop 4
        addi  $t3,$zero,6        # distance 1, rs
        beq   $t3,$t0,A3         # not taken
        addi  $s2,$zero,0x10
        addi  $s2,$s2,0x100
A3:     addi  $s2,$s2,1          # 0x111
        nop 4
        addi  $t4,$zero,6        # distance 1, rt
        bne   $t0,$t4,A4         # taken
        addi  $s3,$zero,0xbad
        addi  $s3,$s3,0x100
A4:     addi  $s3,$s3,1          # 1
        nop 4
        addi  $t5,$zero,5        # distance 2, rs
        nop
        beq   $t5,$t0,A5         # taken
        addi  $s4,$zero,0xbad
        addi  $s4,$s4,0x100
A5:     addi  $s4,$s4,1          # 1
        nop 4
        addi  $t6,$zero,5        # distance 2, rt
        nop
        bne   $t0,$t6,A6         # not taken
        addi  $s5,$zero,0x10
        addi  $s5,$s5,0x100
A6:     addi  $s5,$s5,1          # 0x111
        nop 4
        addi  $t7,$zero,5        # distance 3, rs
        nop 2
        beq   $t7,$t0,A7         # taken
        addi  $s6,$zero,0xbad
        addi  $s6,$s6,0x100
A7:     addi  $s6,$s6,1          # 1
        nop 4
        addi  $t8,$zero,5        # distance 3, rt
        nop 2
        bne   $t0,$t8,A8         # not taken
        addi  $s7,$zero,0x10
        addi  $s7,$s7,0x100
A8:     addi  $s7,$s7,1          # 0x111
        nop 4
        halt
