# T20 - walking-one test of the ALU and of the branch comparator.
#       x = 1 << i for i = 0..31, y = ~x. 21 results per iteration are stored from M[1024] on.
#       $s7 counts wrong branch decisions and must stay 0 (also stored in M[1020]).
# Expected: see Results (golden model); $s7 = 0, M[1020] = 0, $t0 = 0, $t9 = 0x20
        addi  $t0,$zero,1        # x
        addi  $t9,$zero,0        # i
        addi  $t8,$zero,32
        addi  $gp,$zero,1024     # result pointer
        addi  $s7,$zero,0        # error counter
        addi  $a3,$zero,0x5a5    # constant operand
loop:   nor   $t1,$t0,$zero      # y = ~x
        add   $s0,$t0,$t0
        sub   $s1,$zero,$t0
        subu  $s2,$t0,$a3
        addu  $s3,$t1,$a3
        and   $s4,$t1,$a3
        or    $s5,$t0,$a3
        xor   $s6,$t1,$a3
        sw    $s0,0($gp)  ; sw $s1,4($gp)  ; sw $s2,8($gp)  ; sw $s3,12($gp)
        sw    $s4,16($gp) ; sw $s5,20($gp) ; sw $s6,24($gp)
        slt   $s0,$t0,$zero
        slt   $s1,$zero,$t0
        slt   $s2,$t1,$t0
        sltu  $s3,$t0,$t1
        sltu  $s4,$t1,$t0
        sltu  $s5,$zero,$t0
        slti  $s6,$t0,1
        sw    $s0,28($gp) ; sw $s1,32($gp) ; sw $s2,36($gp) ; sw $s3,40($gp)
        sw    $s4,44($gp) ; sw $s5,48($gp) ; sw $s6,52($gp)
        sltiu $s0,$t0,-1
        sra   $s1,$t1,1
        srav  $s2,$t1,$t9
        sllv  $s3,$a3,$t9
        xori  $s4,$t0,0xffff
        andi  $s5,$t1,0xffff
        ori   $s6,$t0,0x8001
        sw    $s0,56($gp) ; sw $s1,60($gp) ; sw $s2,64($gp) ; sw $s3,68($gp)
        sw    $s4,72($gp) ; sw $s5,76($gp) ; sw $s6,80($gp)
        beq   $t0,$zero,bad1     # x differs from 0 in exactly one bit: must NOT be taken
        nop
        nop
c1:     bne   $t0,$zero,ok2      # must be taken
        nop
        nop
        addi  $s7,$s7,0x100
ok2:    xor   $a0,$t1,$t0        # all ones
        beq   $a0,$t1,bad3       # differs in one bit: must NOT be taken
        nop
        nop
c3:     addi  $gp,$gp,84
        sll   $t0,$t0,1
        addi  $t9,$t9,1
        bne   $t9,$t8,loop
        nop
        nop
        sw    $s7,1020($zero)
        halt
bad1:   addi  $s7,$s7,1
        j     c1
bad3:   addi  $s7,$s7,0x10
        j     c3
