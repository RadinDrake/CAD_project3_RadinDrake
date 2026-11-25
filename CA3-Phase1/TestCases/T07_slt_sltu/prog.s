# T07 - SLT / SLTU in isolation (4 nops between instructions).
# $t0=100, $t1=-7 (0xfffffff9), $t2=0x80000000, $t3=0x7fffffff
# Expected: $s0=1 $s1=0 $s2=1 $s3=0 $s4=0 $s5=1 $s6=0 $s7=1 $t4=0 $t5=0 $t6=1 $t7=0
        addi  $t0,$zero,100      ; nop 4
        addi  $t1,$zero,-7       ; nop 4
        addi  $t2,$zero,-32768   ; nop 4
        sll   $t2,$t2,16         ; nop 4     # 0x80000000
        addi  $t3,$zero,0x7fff   ; nop 4
        sll   $t3,$t3,16         ; nop 4
        ori   $t3,$t3,0xffff     ; nop 4     # 0x7fffffff
        slt   $s0,$t1,$t0        ; nop 4     # -7 < 100          -> 1
        slt   $s1,$t0,$t1        ; nop 4     # 100 < -7          -> 0
        slt   $s2,$t2,$t3        ; nop 4     # min < max         -> 1
        slt   $s3,$t3,$t2        ; nop 4     #                   -> 0
        sltu  $s4,$t1,$t0        ; nop 4     # 0xfffffff9 < 100  -> 0
        sltu  $s5,$t0,$t1        ; nop 4     #                   -> 1
        sltu  $s6,$t2,$t3        ; nop 4     # 0x80000000 < 0x7fffffff unsigned -> 0
        sltu  $s7,$t3,$t2        ; nop 4     #                   -> 1
        slt   $t4,$t0,$t0        ; nop 4     # equal             -> 0
        sltu  $t5,$t0,$t0        ; nop 4     # equal             -> 0
        slt   $t6,$t1,$zero      ; nop 4     # -7 < 0            -> 1
        sltu  $t7,$t1,$zero      ; nop 4     #                   -> 0
        halt
