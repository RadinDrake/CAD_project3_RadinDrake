# T32 - JAL link value: used immediately by JR, by an ALU instruction and by SW.
# Expected: $s6=66 $s7=0 $a0=66 $a1=0 $a2=00000038 $a3=00000040 $v0=0000004d $ra=0000004c
#           M[404]=0000004c
        jal   F1                 # 0x00 -> $ra = 4
        addi  $s6,$zero,0x66     # return point
        j     A7
F1:     jr    $ra                # link used immediately
        addi  $s7,$zero,0xbad    # skipped
A7:     nop
        jal   F2                 # 0x18 -> $ra = 0x1c
        addi  $a0,$zero,0x66     # return point
        j     A8
F2:     nop
        jr    $ra
        addi  $a1,$zero,0xbad    # skipped
A8:     nop
        jal   F3                 # 0x34 -> $ra = 0x38
F3:     add   $a2,$ra,$zero      # link used by the very next executed instruction
        jal   F4                 # 0x3c -> $ra = 0x40
F4:     nop
        add   $a3,$ra,$zero      # link used two instructions later
        jal   F5                 # 0x48 -> $ra = 0x4c
F5:     addi  $v0,$ra,1          # 0x4d
        sw    $ra,404($zero)
        nop 4
        halt
