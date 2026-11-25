# T31 - JR whose target register is produced 1 / 2 / 3 instructions earlier by an ALU
#       instruction or by a load, plus "most recent value wins" cases.
# Expected: $s0=1 $s1=1 $s2=1 $s3=1 $s4=1 $s5=1 $s6=0000600d $s7=0000600d
        addi  $t0,$zero,A1       # ALU, distance 1
        jr    $t0
        addi  $s0,$zero,0xbad
        addi  $s0,$s0,0x100
A1:     addi  $s0,$s0,1          # 1
        nop 4
        addi  $t1,$zero,A2       # ALU, distance 2
        nop
        jr    $t1
        addi  $s1,$zero,0xbad
        addi  $s1,$s1,0x100
A2:     addi  $s1,$s1,1
        nop 4
        addi  $t2,$zero,A3       # ALU, distance 3
        nop 2
        jr    $t2
        addi  $s2,$zero,0xbad
        addi  $s2,$s2,0x100
A3:     addi  $s2,$s2,1
        nop 4
        addi  $t3,$zero,A4
        sw    $t3,400($zero)
        nop 4
        lw    $t4,400($zero)     # load, distance 1
        jr    $t4
        addi  $s3,$zero,0xbad
        addi  $s3,$s3,0x100
A4:     addi  $s3,$s3,1
        nop 4
        addi  $t3,$zero,A5
        sw    $t3,400($zero)
        nop 4
        lw    $t5,400($zero)     # load, distance 2
        nop
        jr    $t5
        addi  $s4,$zero,0xbad
        addi  $s4,$s4,0x100
A5:     addi  $s4,$s4,1
        nop 4
        addi  $t3,$zero,A6
        sw    $t3,400($zero)
        nop 4
        lw    $t6,400($zero)     # load, distance 3
        nop 2
        jr    $t6
        addi  $s5,$zero,0xbad
        addi  $s5,$s5,0x100
A6:     addi  $s5,$s5,1
        nop 4
        addi  $t7,$zero,BAD1     # older value
        addi  $t7,$zero,GOOD1    # newer value must be used
        jr    $t7
        nop
BAD1:   addi  $s6,$zero,0xbad
        nop 4
        halt
GOOD1:  addi  $s6,$zero,0x600d
        nop 4
        addi  $t8,$zero,BAD2
        addi  $t8,$zero,GOOD2
        nop
        jr    $t8
        nop
BAD2:   addi  $s7,$zero,0xbad
        nop 4
        halt
GOOD2:  addi  $s7,$zero,0x600d
        nop 4
        halt
