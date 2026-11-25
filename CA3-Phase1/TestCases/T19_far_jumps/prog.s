# T19 - control transfers across the whole 1024-word Instruction Memory
#       (long forward / backward BEQ offsets, J / JAL / JR to high addresses).
# Expected: $s0=1 $s1=2 $s2=3 $s3=4 $s4=5 $s5=6 $s6=7 $s7=8
#           $t0=000003f8 (link of the JAL at 0x3f4), $t2=00000fe8 (link of the last JAL at 0xfe4)
#           $ra=00000fe8, M[4092]=00000fe8
        addi  $s0,$zero,1
        j     FAR1
        nop 250
BACK1:  addi  $s2,$zero,3
        jal   FAR2
        addi  $s4,$zero,5        # return point
        beq   $zero,$zero,FAR3   # long forward branch
        nop 250
FAR1:   addi  $s1,$zero,2
        beq   $s1,$s1,BACK1      # long backward branch
        nop 250
FAR2:   addi  $s3,$zero,4
        add   $t0,$ra,$zero
        jr    $ra
        nop 200
FAR3:   addi  $s5,$zero,6
        addi  $t1,$zero,FAR4
        jr    $t1
        nop 40
FAR4:   addi  $s6,$zero,7
        bne   $s6,$zero,FAR5
        nop 10
FAR5:   addi  $s7,$zero,8
        jal   LAST
        nop 2
LAST:   add   $t2,$ra,$zero
        sw    $ra,4092($zero)
        halt
