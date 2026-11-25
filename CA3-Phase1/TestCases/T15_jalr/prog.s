# T15 - JALR in isolation (operands settled, 4 nops).
#   case 1: jalr $t2        (rd = $ra by default)   at address 0x18 -> $ra = 0000001c
#   case 2: jalr $a1,$t4    (explicit rd)           at address 0x34 -> $a1 = 00000038
#   case 3: jalr $t5,$t6    (explicit rd)           at address 0x50 -> $t5 = 00000054
# The program does not return through the link registers, it only checks that
# the jump is performed, the following instruction is skipped and the link is written.
# Expected: $ra=0000001c $a1=00000038 $t5=00000054 $s0=0 $s1=1 $s2=0 $s3=3 $s4=0 $s5=5
        addi  $t2,$zero,T3
        addi  $t4,$zero,T5
        addi  $t6,$zero,T7
        nop 3
        jalr  $t2                # link in $ra
        addi  $s0,$zero,0xbad    # skipped
T3:     addi  $s1,$zero,1
        nop 4
        jalr  $a1,$t4            # link in $a1
        addi  $s2,$zero,0xbad    # skipped
T5:     addi  $s3,$zero,3
        nop 4
        jalr  $t5,$t6            # link in $t5
        addi  $s4,$zero,0xbad    # skipped
T7:     addi  $s5,$zero,5
        nop 4
        halt
