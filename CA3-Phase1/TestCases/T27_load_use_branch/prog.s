# T27 - LW immediately followed by a branch that compares the loaded value.
# data50.mem: M[4]=7
# Expected: $s0=1 (taken, wrong path skipped) | $s1=111 (not taken, both ADDIs executed)
#           $s2=1 | $s3=111
        addi  $t0,$zero,7
        nop 4
        lw    $t1,4($zero)       # 7
        beq   $t0,$t1,A1         # taken
        addi  $s0,$zero,0xbad
        addi  $s0,$s0,0x100
A1:     addi  $s0,$s0,1          # 1
        nop 4
        lw    $t2,4($zero)
        bne   $t2,$t0,A2         # not taken
        addi  $s1,$zero,0x10     # <- first instruction after the dependent one
        addi  $s1,$s1,0x100
A2:     addi  $s1,$s1,1          # 0x111
        nop 4
        lw    $t3,4($zero)
        bne   $t0,$zero,A3       # taken, does not depend on the load
        addi  $s2,$zero,0xbad
        addi  $s2,$s2,0x100
A3:     addi  $s2,$s2,1          # 1
        nop 4
        lw    $t4,4($zero)
        beq   $t4,$zero,A4       # not taken (7 != 0)
        addi  $s3,$zero,0x10
        addi  $s3,$s3,0x100
A4:     addi  $s3,$s3,1          # 0x111
        nop 4
        halt
