# T40 - integrated program written the natural way: sum of the first 10 words of the
#       Data Memory, result stored in M[400].
# data50.mem words 0..9: 22 07 17 20 05 3e 4e 01 31 12  -> sum = 0x135
# Expected: $s0 = 00000135, $t0 = 00000028, M[400] = 00000135, M[0] unchanged
        addi  $t0,$zero,0        # pointer
        addi  $t1,$zero,40       # end pointer
        addi  $s0,$zero,0        # sum
loop:   lw    $t2,0($t0)
        add   $s0,$s0,$t2        # uses the loaded value immediately
        addi  $t0,$t0,4
        bne   $t0,$t1,loop
        sw    $s0,400($zero)
        halt
