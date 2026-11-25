# T29 - LW whose destination is $zero. The loaded value is discarded, so the following
#       instructions do not really depend on it and nothing should happen.
# Expected: $s0=1 $s1=2 $s2=3 $s3=4 $s4=5
        lw    $zero,4($zero)     # result discarded
        nop                      # (sll $0,$0,0 : its rs/rt fields are 0)
        addi  $s0,$zero,1
        addi  $s1,$zero,2
        nop 4
        lw    $zero,8($zero)     # result discarded
        addi  $s2,$zero,3        # reads $zero as rs
        addi  $s3,$zero,4
        addi  $s4,$zero,5
        nop 4
        halt
