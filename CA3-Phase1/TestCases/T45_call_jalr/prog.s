# T45 - integrated program: call through a function pointer with JALR and return with JR $ra.
# Expected: $s0 = 0000000a (2*5), $s1 = 00000001 (the code after the call is reached once),
#           $ra = 00000014
        addi  $a0,$zero,5
        addi  $s1,$zero,0
        addi  $t0,$zero,dbl      # function pointer
        nop
        jalr  $t0                # 0x10 -> $ra = 0x14
        add   $s0,$v0,$zero      # return point
        addi  $s1,$s1,1
        nop 4
        halt
dbl:    add   $v0,$a0,$a0
        nop 2
        jr    $ra
