# T23 - an instruction that "writes" $zero must not forward its result.
# Expected: $s0=5 $s1=5 $s2=5 $s3=5 $s4=1 $s7=0 $t1=00000022 $k0=0 ; M[400]=0, M[404]=5
        addi  $t0,$zero,5
        addi  $zero,$zero,77
        add   $s0,$zero,$t0      # distance 1, rs  -> 5
        addi  $zero,$zero,77
        add   $s1,$t0,$zero      # distance 1, rt  -> 5
        addi  $zero,$zero,77
        nop
        add   $s2,$zero,$t0      # distance 2, rs  -> 5
        addi  $zero,$zero,77
        nop
        add   $s3,$t0,$zero      # distance 2, rt  -> 5
        add   $zero,$t0,$t0
        addi  $s4,$zero,1        # 1
        add   $zero,$t0,$t0
        sw    $zero,400($zero)   # M[400] = 0
        addi  $zero,$zero,4
        beq   $zero,$t0,bad      # 0 != 5 : not taken
        addi  $zero,$zero,5
        nop
        bne   $zero,$zero,bad    # not taken
        sll   $zero,$t0,2
        or    $s7,$zero,$zero    # 0
        addi  $zero,$zero,400
        lw    $t1,0($zero)       # M[0] = 0x22 (base must be 0, not 400)
        addi  $zero,$zero,8
        sw    $t0,404($zero)     # M[404] = 5 (base must be 0)
        nop 4
        halt
bad:    addi  $k0,$zero,0xbad
        nop 4
        halt
