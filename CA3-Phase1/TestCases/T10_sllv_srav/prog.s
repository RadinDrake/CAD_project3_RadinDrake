# T10 - SLLV / SRAV (shift amount = low 5 bits of rs) in isolation.
# $t1 = 0x87654321, $t0 = 0x00000f35, $t2 = 4, $t3 = 31, $t4 = 36 (low 5 bits = 4), $t5 = 0, $t6 = -1 (low 5 bits = 31)
# Expected: $s0=76543210 $s1=80000000 $s2=76543210 $s3=87654321 $s4=80000000
#           $s5=f8765432 $s6=ffffffff $s7=f8765432 $t7=000000f3 $t8=87654321 $t9=ffffffff
        addi  $t1,$zero,-30875   ; nop 4
        sll   $t1,$t1,16         ; nop 4
        ori   $t1,$t1,0x4321     ; nop 4     # 0x87654321
        addi  $t0,$zero,0x0f35   ; nop 4
        addi  $t2,$zero,4        ; nop 4
        addi  $t3,$zero,31       ; nop 4
        addi  $t4,$zero,36       ; nop 4
        addi  $t5,$zero,0        ; nop 4
        addi  $t6,$zero,-1       ; nop 4
        sllv  $s0,$t1,$t2        ; nop 4     # << 4
        sllv  $s1,$t1,$t3        ; nop 4     # << 31
        sllv  $s2,$t1,$t4        ; nop 4     # << (36 & 31) = << 4
        sllv  $s3,$t1,$t5        ; nop 4     # << 0
        sllv  $s4,$t0,$t6        ; nop 4     # << 31
        srav  $s5,$t1,$t2        ; nop 4     # >>> 4
        srav  $s6,$t1,$t3        ; nop 4     # >>> 31
        srav  $s7,$t1,$t4        ; nop 4     # >>> 4
        srav  $t7,$t0,$t2        ; nop 4     # positive value
        srav  $t8,$t1,$t5        ; nop 4     # >>> 0
        srav  $t9,$t1,$t6        ; nop 4     # >>> 31
        halt
