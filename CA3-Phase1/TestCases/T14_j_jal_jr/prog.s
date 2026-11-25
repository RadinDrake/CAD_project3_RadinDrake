# T14 - J / JAL / JR with settled operands.
# Expected: $s0=0 $s1=1 $s2=2 $s3=3 $s4=0 $s5=5 $t1=00000018 (return address of the JAL at 0x14)
#           $ra=00000018 $t0=1
        addi  $t0,$zero,1
        j     L1
        addi  $s0,$zero,0xbad    # skipped
        addi  $s0,$s0,0xbad      # skipped
L1:     addi  $s1,$zero,1
        jal   F1                 # at address 0x14 -> $ra = 0x18
        addi  $s2,$zero,2        # executed after the return
        j     L2
F1:     addi  $s3,$zero,3
        nop 4
        jr    $ra
        addi  $s4,$zero,0xbad    # skipped
L2:     addi  $s5,$zero,5
        nop 4
        add   $t1,$ra,$zero
        nop 4
        halt
