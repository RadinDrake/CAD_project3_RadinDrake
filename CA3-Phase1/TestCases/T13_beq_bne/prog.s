# T13 - BEQ / BNE with settled operands (4 nops before each branch), taken and not taken,
#       forward and backward. The instruction after every taken branch is an ADDI.
# Expected: $s0=0 $s1=1 $s2=4 $s3=3 $s4=0 $s5=5 $s6=c $s7=7 $a0=3 $a2=77 $a3=0 $v0=11 $v1=0 $k0=22
        addi  $t0,$zero,5
        addi  $t1,$zero,5
        addi  $t2,$zero,6
        nop 4
        beq   $t0,$t1,L1         # taken
        addi  $s0,$zero,0xbad    # must be skipped
        addi  $s0,$s0,0xbad      # must be skipped
L1:     addi  $s1,$zero,1
        nop 4
        beq   $t0,$t2,L2         # not taken
        addi  $s2,$zero,2        # executed
        addi  $s2,$s2,2          # executed -> 4
L2:     addi  $s3,$zero,3
        nop 4
        bne   $t0,$t2,L3         # taken
        addi  $s4,$zero,0xbad
        addi  $s4,$s4,0xbad
L3:     addi  $s5,$zero,5
        nop 4
        bne   $t0,$t1,L4         # not taken
        addi  $s6,$zero,6
        addi  $s6,$s6,6          # 12
L4:     addi  $s7,$zero,7
        nop 4
        addi  $a0,$zero,0        # backward branch: loop 3 times
        addi  $a1,$zero,3
        nop 4
loop:   addi  $a0,$a0,1
        nop 4
        bne   $a0,$a1,loop
        addi  $a2,$zero,0x77
        nop 4
        beq   $t2,$t2,L5         # same register: always taken
        addi  $a3,$zero,0xbad
L5:     bne   $t2,$t2,L6         # never taken
        addi  $v0,$zero,0x11
L6:     beq   $zero,$zero,L7     # unconditional
        addi  $v1,$zero,0xbad
L7:     addi  $k0,$zero,0x22
        nop 4
        halt
