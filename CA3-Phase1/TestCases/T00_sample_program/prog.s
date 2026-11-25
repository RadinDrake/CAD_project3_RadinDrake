# T00 - the example program shipped with the assembler (sum 1..5 with a loop).
# Expected: $s0 = 0000000f, M[0] = 0000000f, $s1 = 00000007, $t0 = 0
        addi $t0,$zero,5        # counter
        addi $s0,$zero,0        # sum
loop:   add  $s0,$s0,$t0
        addi $t0,$t0,-1
        bne  $t0,$zero,loop
        sw   $s0,0($zero)       # M[0] = 15
        lw   $s1,4($zero)       # $s1 = M[4] (initial value from data50.mem)
        halt
