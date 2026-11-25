# T03 - ANDI / ORI / XORI in isolation: the immediate must be ZERO-extended.
# $t1 = 0xffffffff, $t0 = 0x00000064, $t3 = 0x7fffffff
# Expected: $s0=0000ffff $s1=00008f0f $s2=00008064 $s3=ffffffff $s4=ffff0000 $s5=0000009b
#           $s6=00008000 $s7=00008000 $t4=0000ff00 $t5=ffff5555 $t6=00000000
        addi  $t0,$zero,100      ; nop 4
        addi  $t1,$zero,-1       ; nop 4
        addi  $t3,$zero,0x7fff   ; nop 4
        sll   $t3,$t3,16         ; nop 4
        ori   $t3,$t3,0xffff     ; nop 4     # 0x7fffffff
        andi  $s0,$t1,0xffff     ; nop 4     # 0x0000ffff (not sign-extended)
        andi  $s1,$t1,0x8f0f     ; nop 4     # 0x00008f0f
        ori   $s2,$t0,0x8000     ; nop 4     # 0x00008064
        ori   $s3,$t1,0x00f0     ; nop 4     # 0xffffffff
        xori  $s4,$t1,0xffff     ; nop 4     # 0xffff0000
        xori  $s5,$t0,0x00ff     ; nop 4     # 0x0000009b
        ori   $s6,$zero,0x8000   ; nop 4     # 0x00008000
        xori  $s7,$zero,0x8000   ; nop 4     # 0x00008000
        andi  $t4,$t3,0xff00     ; nop 4     # 0x0000ff00
        xori  $t5,$t1,0xaaaa     ; nop 4     # 0xffff5555
        andi  $t6,$t0,0          ; nop 4     # 0
        halt
