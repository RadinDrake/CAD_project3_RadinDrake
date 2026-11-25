# T11 - SRLV (logical right shift, amount = low 5 bits of rs) in isolation.
# $t0 = 0x00007654, $t1 = 0xffffffff, $t2 = 0xffff8000, $t3 = 1, $t4 = 8, $t5 = 36 (-> 4)
# Expected: $s0=00003b2a $s1=00000076 $s2=7fffffff $s3=00ffffff $s4=00ffff80 $s5=0fffffff
#           $s6=00000765 $s7=00007654 $t6=00000000 $t7=00000000 $t8=00000000 $t9=00000000
        addi  $t0,$zero,0x7654   ; nop 4
        addi  $t1,$zero,-1       ; nop 4
        addi  $t2,$zero,-32768   ; nop 4
        addi  $t3,$zero,1        ; nop 4
        addi  $t4,$zero,8        ; nop 4
        addi  $t5,$zero,36       ; nop 4
        srlv  $s0,$t0,$t3        ; nop 4     # 0x7654 >> 1
        srlv  $s1,$t0,$t4        ; nop 4     # 0x7654 >> 8
        srlv  $s2,$t1,$t3        ; nop 4     # 0xffffffff >> 1
        srlv  $s3,$t1,$t4        ; nop 4     # 0xffffffff >> 8
        srlv  $s4,$t2,$t4        ; nop 4     # 0xffff8000 >> 8
        srlv  $s5,$t1,$t5        ; nop 4     # 0xffffffff >> 4
        srlv  $s6,$t0,$t5        ; nop 4     # 0x7654 >> 4
        srlv  $s7,$t0,$zero      ; nop 4     # >> 0
        srlv  $t6,$t3,$t0        ; nop 4     # 1 >> (0x7654 & 31 = 20) = 0
        srlv  $t7,$t0,$t0        ; nop 4     # 0x7654 >> 20 = 0
        srlv  $t8,$t3,$t5        ; nop 4     # 1 >> 4 = 0
        srlv  $t9,$t3,$t4        ; nop 4     # 1 >> 8 = 0
        halt
