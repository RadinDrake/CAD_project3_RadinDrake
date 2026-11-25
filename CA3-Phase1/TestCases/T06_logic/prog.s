# T06 - AND / OR / XOR / NOR in isolation (4 nops between instructions).
# $t0 = 0x00ff5a5a, $t1 = 0xf0f0ffff
# Expected: $s0=00f05a5a $s1=f0ffffff $s2=f00fa5a5 $s3=0f000000 $s4=ffffffff $s5=ff00a5a5
#           $s6=00000000 $s7=00ff5a5a $t4=00ff5a5a
        addi  $t0,$zero,0x00ff   ; nop 4
        sll   $t0,$t0,16         ; nop 4
        ori   $t0,$t0,0x5a5a     ; nop 4     # 0x00ff5a5a
        addi  $t1,$zero,-3856    ; nop 4     # 0xfffff0f0
        sll   $t1,$t1,16         ; nop 4
        ori   $t1,$t1,0xffff     ; nop 4     # 0xf0f0ffff
        and   $s0,$t0,$t1        ; nop 4
        or    $s1,$t0,$t1        ; nop 4
        xor   $s2,$t0,$t1        ; nop 4
        nor   $s3,$t0,$t1        ; nop 4
        nor   $s4,$zero,$zero    ; nop 4     # 0xffffffff
        nor   $s5,$t0,$zero      ; nop 4     # ~t0
        and   $s6,$t0,$zero      ; nop 4     # 0
        or    $s7,$t0,$zero      ; nop 4     # t0
        xor   $t4,$zero,$t0      ; nop 4     # t0
        halt
