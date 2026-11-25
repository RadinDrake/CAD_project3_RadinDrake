# T05 - ADD / ADDU / SUB / SUBU in isolation (4 nops between instructions).
# $t0=100, $t1=-7, $t2=0x80000000, $t3=0x7fffffff
# Expected: $s0=0000005d $s1=80000063 $s2=fffffff2 $s3=0000006b $s4=ffffff95 $s5=7fffff9c
#           $s6=ffffff9c $s7=00000000 $t4=fffffffe $t5=00000001 $t6=80000000
        addi  $t0,$zero,100      ; nop 4
        addi  $t1,$zero,-7       ; nop 4
        addi  $t2,$zero,-32768   ; nop 4
        sll   $t2,$t2,16         ; nop 4     # 0x80000000
        addi  $t3,$zero,0x7fff   ; nop 4
        sll   $t3,$t3,16         ; nop 4
        ori   $t3,$t3,0xffff     ; nop 4     # 0x7fffffff
        add   $s0,$t0,$t1        ; nop 4     # 93
        add   $s1,$t3,$t0        ; nop 4     # overflow ignored
        addu  $s2,$t1,$t1        ; nop 4     # -14
        sub   $s3,$t0,$t1        ; nop 4     # 107
        sub   $s4,$t1,$t0        ; nop 4     # -107
        subu  $s5,$t2,$t0        ; nop 4     # wraps
        sub   $s6,$zero,$t0      ; nop 4     # -100
        subu  $s7,$t0,$t0        ; nop 4     # 0
        addu  $t4,$t3,$t3        ; nop 4     # 0xfffffffe
        sub   $t5,$t2,$t3        ; nop 4     # 0x80000000 - 0x7fffffff = 1
        add   $t6,$t2,$zero      ; nop 4     # 0x80000000
        halt
