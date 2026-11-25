# T21 - data forwarding between ALU instructions (no nops between producer and consumer).
#   distance 1 (EX/MEM -> EX), distance 2 (MEM/WB -> EX), distance 3 (write and read in the same cycle),
#   on rs and on rt, "double hazard" (the most recent value must win), chains, I-type consumers.
# Expected: $s0=5 $s1=7 $s2=9 $s3=b $s4=d $s5=f $s6=2 $s7=2 $a0=8
#           $a3=00000046 $v0=ffffffba $v1=0000008c $t8=9 $t9=00000019
        addi  $t0,$zero,5
        add   $s0,$t0,$zero      # rs, distance 1
        addi  $t1,$zero,7
        add   $s1,$zero,$t1      # rt, distance 1
        addi  $t2,$zero,9
        nop
        add   $s2,$t2,$zero      # rs, distance 2
        addi  $t3,$zero,11
        nop
        add   $s3,$zero,$t3      # rt, distance 2
        addi  $t4,$zero,13
        nop 2
        add   $s4,$t4,$zero      # rs, distance 3
        addi  $t5,$zero,15
        nop 2
        add   $s5,$zero,$t5      # rt, distance 3
        addi  $t6,$zero,1
        addi  $t6,$zero,2
        add   $s6,$t6,$zero      # double hazard on rs -> 2
        addi  $t7,$zero,1
        addi  $t7,$zero,2
        add   $s7,$zero,$t7      # double hazard on rt -> 2
        addi  $a0,$zero,1
        add   $a0,$a0,$a0
        add   $a0,$a0,$a0
        add   $a0,$a0,$a0        # chain -> 8
        addi  $a1,$zero,100
        addi  $a2,$zero,30
        sub   $a3,$a1,$a2        # 70  (rs distance 2, rt distance 1)
        sub   $v0,$a2,$a1        # -70 (rs distance 2, rt distance 3)
        sub   $v1,$a3,$v0        # 140 (rs distance 2, rt distance 1)
        addi  $t8,$zero,3
        addi  $t8,$t8,3
        addi  $t8,$t8,3          # 9
        ori   $t9,$t8,0x10       # 0x19
        nop 4
        halt
