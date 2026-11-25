# T08 - SLL / SRA (shift amount in shamt) in isolation (4 nops between instructions).
# $t1 = 0x87654321 (negative), $t0 = 0x00000f35 (positive)
# Expected: $s0=76543210 $s1=80000000 $s2=87654321 $s3=00001e6a
#           $s4=f8765432 $s5=ffffffff $s6=000000f3 $s7=c3b2a190 $t4=87654321 $t5=ffff8765
        addi  $t1,$zero,-30875   ; nop 4     # 0xffff8765
        sll   $t1,$t1,16         ; nop 4
        ori   $t1,$t1,0x4321     ; nop 4     # 0x87654321
        addi  $t0,$zero,0x0f35   ; nop 4
        sll   $s0,$t1,4          ; nop 4
        sll   $s1,$t1,31         ; nop 4
        sll   $s2,$t1,0          ; nop 4
        sll   $s3,$t0,1          ; nop 4
        sra   $s4,$t1,4          ; nop 4     # sign bit is copied in
        sra   $s5,$t1,31         ; nop 4
        sra   $s6,$t0,4          ; nop 4     # positive value: zeros are shifted in
        sra   $s7,$t1,1          ; nop 4
        sra   $t4,$t1,0          ; nop 4
        sra   $t5,$t1,16         ; nop 4
        halt
