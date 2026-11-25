# T01 - ADDI / ADDIU in isolation.
# Every instruction is followed by 4 nops, so no forwarding / stall / flush is involved.
# Expected: $t0=00000064 $t1=fffffff9 $s0=0000007b $s1=fffffff6 $s2=00000000 $s3=00007fff
#           $s4=ffff8000 $s5=00000063 $s6=00007ff8 $s7=ffff8000
#           $t2=7fffffff $t3=80000000 $t4=80000000 $t5=7fffffff   (overflow is ignored)
        addi  $t0,$zero,100      ; nop 4     # 100
        addi  $t1,$zero,-7       ; nop 4     # sign-extended immediate
        addi  $s0,$t0,23         ; nop 4     # 123
        addi  $s1,$t1,-3         ; nop 4     # -10
        addi  $s2,$t1,7          ; nop 4     # 0
        addi  $s3,$zero,0x7fff   ; nop 4     # largest positive immediate
        addi  $s4,$zero,-32768   ; nop 4     # most negative immediate
        addiu $s5,$t0,-1         ; nop 4     # 99
        addiu $s6,$t1,0x7fff     ; nop 4     # 0x7ff8
        addiu $s7,$zero,-32768   ; nop 4     # 0xffff8000 (ADDIU also sign-extends)
        addi  $t2,$zero,0x7fff   ; nop 4
        sll   $t2,$t2,16         ; nop 4
        ori   $t2,$t2,0xffff     ; nop 4     # 0x7fffffff
        addi  $t3,$t2,1          ; nop 4     # wraps to 0x80000000
        addiu $t4,$t2,1          ; nop 4     # wraps to 0x80000000
        addi  $t5,$t3,-1         ; nop 4     # wraps back to 0x7fffffff
        halt
