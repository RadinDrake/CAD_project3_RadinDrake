# T34 - a SW sits right after a TAKEN conditional branch. It is on the wrong path and
#       must not change the Data Memory at all.
# data50.mem: M[0]=0x22, M[20]=0x3e, M[24]=0x4e, M[400]=7
# Expected: Data Memory completely unchanged ; $s0=1 $s1=2 $s2=00000022 (value of M[0])
        addi  $t0,$zero,0x111
        addi  $t1,$zero,12
        nop 4
        beq   $zero,$zero,L1     # taken
        sw    $t0,8($t1)         # wrong path (would write M[20])
        sw    $t0,12($t1)        # wrong path (would write M[24])
L1:     addi  $s0,$zero,1
        nop 4
        bne   $t0,$zero,L2       # taken
        sw    $t0,400($zero)     # wrong path (would write M[400])
L2:     addi  $s1,$zero,2
        nop 4
        lw    $s2,0($zero)       # M[0] must still be 0x22
        nop 4
        halt
