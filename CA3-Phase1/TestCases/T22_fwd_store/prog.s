# T22 - forwarding into SW (store data and base register) and SW followed by LW of the same word.
# Expected memory: M[416]=77 M[420]=78 M[424]=78 M[428]=78 M[432]=55 M[436]=79 M[440]=1b8
# Expected regs  : $at=55 $v0=79 $v1=000001b8 $gp=79 $sp=000001b8 $fp=55
        addi  $gp,$zero,0x77
        sw    $gp,416($zero)     # store data, distance 1
        addi  $gp,$zero,0x78
        nop
        sw    $gp,420($zero)     # store data, distance 2
        addi  $sp,$zero,424
        sw    $gp,0($sp)         # base, distance 1
        addi  $sp,$zero,428
        nop
        sw    $gp,0($sp)         # base, distance 2
        addi  $fp,$zero,0x55
        addi  $sp,$zero,432
        sw    $fp,0($sp)         # data distance 2, base distance 1
        lw    $at,0($sp)         # read back immediately
        addi  $gp,$zero,0x79
        nop 2
        sw    $gp,436($zero)     # distance 3
        nop
        lw    $v0,436($zero)     # read back, distance 2
        addi  $sp,$zero,440
        sw    $sp,0($sp)         # same register is base and data
        nop 2
        lw    $v1,440($zero)
        nop 4
        halt
