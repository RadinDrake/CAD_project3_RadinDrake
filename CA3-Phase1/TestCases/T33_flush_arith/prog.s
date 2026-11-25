# T33 - control hazards: the instructions fetched after a taken BEQ / BNE / J / JAL / JR
#       are ADDI / ADD / LW (or another conditional branch) and must have no effect.
# Expected: $s0=1 $s1=2 $s2=3 $s3=4 $s4=5 $s5=6 and $t0..$t7 = 0, $s6 = 0, $ra=00000078
        addi  $a0,$zero,L5
        nop 4
        beq   $zero,$zero,L1     # taken
        addi  $t0,$zero,0xbad    # wrong path
        addi  $t1,$zero,0xbad    # wrong path
        addi  $t0,$t0,1          # wrong path
L1:     addi  $s0,$zero,1
        nop 4
        bne   $a0,$zero,L2       # taken
        lw    $t2,4($zero)       # wrong path
        add   $t3,$a0,$a0        # wrong path
L2:     addi  $s1,$zero,2
        nop 4
        j     L3
        addi  $t4,$zero,0xbad    # wrong path
L3:     addi  $s2,$zero,3
        nop 4
        jal   L4                 # at 0x74 -> $ra = 0x78
        addi  $t5,$zero,0xbad    # wrong path
        lw    $t6,4($zero)       # wrong path
L4:     addi  $s3,$zero,4
        nop 4
        jr    $a0
        addi  $t7,$zero,0xbad    # wrong path
L5:     addi  $s4,$zero,5
        nop 4
        beq   $zero,$zero,L6     # taken
        beq   $zero,$zero,BAD    # wrong path: a "taken" branch that must be ignored
        bne   $a0,$zero,BAD      # wrong path
L6:     addi  $s5,$zero,6
        nop 4
        halt
BAD:    addi  $s6,$zero,0xbad
        nop 4
        halt
