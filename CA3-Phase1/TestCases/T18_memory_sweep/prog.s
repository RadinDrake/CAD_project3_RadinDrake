# T18 - Data Memory address decoding: write M[a] = a xor 0x5a5 into all 1024 words.
#       Any aliasing between two addresses would leave a wrong value somewhere.
#       (a NOP is placed after the loop branch on purpose, see T37)
# Expected: M[a] = a ^ 0x5a5 for a = 0,4,...,4092 ; $t0 = 00001000 ; $t2 = 00000a59
        addi  $t0,$zero,0
        addi  $t1,$zero,4096
wloop:  xori  $t2,$t0,0x5a5
        sw    $t2,0($t0)
        addi  $t0,$t0,4
        bne   $t0,$t1,wloop
        nop
        halt
