# T35 - a jump (J / JAL / JR) sits right after a TAKEN conditional branch.
#       It is on the wrong path and must be ignored.
# Expected: $s0=1 $s1=2 $s2=3 ; $s4=$s5=$s6=0 ; $ra=0
        addi  $t1,$zero,BAD3     # target register of the wrong-path JR
        nop 4
        beq   $zero,$zero,OK1    # taken
        j     BAD1               # wrong path
OK1:    addi  $s0,$zero,1        # correct path
C2:     nop 4
        bne   $t1,$zero,OK2      # taken
        jal   BAD2               # wrong path
OK2:    addi  $s1,$zero,2        # correct path
C3:     nop 4
        beq   $t1,$t1,OK3        # taken
        jr    $t1                # wrong path
OK3:    addi  $s2,$zero,3        # correct path
C4:     nop 4
        halt
BAD1:   addi  $s4,$zero,0xbad    # reached only if the wrong-path J is executed
        j     C2
BAD2:   addi  $s5,$zero,0xbad    # reached only if the wrong-path JAL is executed
        j     C3
BAD3:   addi  $s6,$zero,0xbad    # reached only if the wrong-path JR is executed
        j     C4
