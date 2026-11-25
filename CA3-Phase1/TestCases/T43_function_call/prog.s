# T43 - integrated program: nested function calls with JAL / JR and a stack in memory.
#       main calls sum3(5,6,7) which calls add2 twice. Written so that no instruction uses a
#       register loaded by the previous instruction and no SW / jump follows a taken branch.
# Expected: $v0 = 00000012 (18), $s0 = 00000012, $sp = 00000800, $ra = 00000014, M[2044] = 00000014
        addi  $sp,$zero,2048     # stack pointer
        addi  $a0,$zero,5
        addi  $a1,$zero,6
        addi  $a2,$zero,7
        jal   sum3               # at 0x10 -> $ra = 0x14
        add   $s0,$v0,$zero      # result
        nop 4
        halt
sum3:   addi  $sp,$sp,-4
        sw    $ra,0($sp)         # save return address
        jal   add2               # v0 = a0 + a1
        add   $a0,$v0,$zero
        add   $a1,$a2,$zero
        jal   add2               # v0 = (a0+a1) + a2
        lw    $ra,0($sp)         # restore return address
        addi  $sp,$sp,4          # independent of $ra
        jr    $ra                # distance 2 from the load
add2:   add   $v0,$a0,$a1
        jr    $ra
