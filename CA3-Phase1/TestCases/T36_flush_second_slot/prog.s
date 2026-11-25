# T36 - (a) SW / J in the SECOND position after a taken branch,
#       (b) SW / J directly after J, JAL and JR,
#       (c) SW / J directly after a NOT-taken branch (must be executed normally).
# Expected: Data Memory: only M[440] = 00000111 ; $s0=1 $s1=2 $s2=3 $s3=4 $s4=5 $s5=6 $s6=7 ; $s7=0
        addi  $t0,$zero,0x111
        addi  $t1,$zero,L5
        nop 4
        beq   $zero,$zero,L1     # taken
        nop
        sw    $t0,404($zero)     # wrong path, second slot
L1:     addi  $s0,$zero,1
        nop 4
        bne   $t0,$zero,L2       # taken
        nop
        j     BAD                # wrong path, second slot
L2:     addi  $s1,$zero,2
        nop 4
        j     L3
        sw    $t0,408($zero)     # wrong path after J
L3:     addi  $s2,$zero,3
        nop 4
        jal   L4
        j     BAD                # wrong path after JAL
L4:     addi  $s3,$zero,4
        nop 4
        jr    $t1
        sw    $t0,412($zero)     # wrong path after JR
L5:     addi  $s4,$zero,5
        nop 4
        beq   $t0,$zero,BAD      # NOT taken
        sw    $t0,440($zero)     # executed: M[440] = 0x111
        addi  $s5,$zero,6
        nop 4
        bne   $zero,$zero,BAD    # NOT taken
        j     L6                 # executed
        addi  $s7,$zero,0xbad    # skipped by the J
L6:     addi  $s6,$zero,7
        nop 4
        halt
BAD:    addi  $s7,$zero,0xbad
        nop 4
        halt
