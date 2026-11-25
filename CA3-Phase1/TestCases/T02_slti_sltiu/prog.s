# T02 - SLTI / SLTIU in isolation (4 nops between instructions).
# $t2 = 0x80000000 (most negative), $t3 = 0x7fffffff (most positive), $t1 = 0xffffffff
# Expected: $s0=1 $s1=0 $s2=1 $s3=0 $s4=1 $s5=0 $s6=0
#           $s7=0 $t4=1 $t5=1 $t6=1 $t7=0 $t8=0 $t9=1
        addi  $t2,$zero,-32768   ; nop 4
        sll   $t2,$t2,16         ; nop 4     # 0x80000000
        addi  $t3,$zero,0x7fff   ; nop 4
        sll   $t3,$t3,16         ; nop 4
        ori   $t3,$t3,0xffff     ; nop 4     # 0x7fffffff
        addi  $t1,$zero,-1       ; nop 4     # 0xffffffff
        slti  $s0,$t2,0          ; nop 4     # 1  (negative < 0)
        slti  $s1,$t3,0          ; nop 4     # 0
        slti  $s2,$t2,-1         ; nop 4     # 1
        slti  $s3,$t3,0x7fff     ; nop 4     # 0
        slti  $s4,$zero,1        ; nop 4     # 1
        slti  $s5,$zero,-1       ; nop 4     # 0
        slti  $s6,$zero,0        ; nop 4     # 0
        sltiu $s7,$t2,0          ; nop 4     # 0
        sltiu $t4,$t2,-1         ; nop 4     # 1  (0x80000000 < 0xffffffff unsigned)
        sltiu $t5,$t3,-32768     ; nop 4     # 1  (0x7fffffff < 0xffff8000 unsigned)
        sltiu $t6,$zero,1        ; nop 4     # 1
        sltiu $t7,$t1,-1         ; nop 4     # 0  (equal)
        sltiu $t8,$t1,1          ; nop 4     # 0
        sltiu $t9,$zero,-1       ; nop 4     # 1
        halt
