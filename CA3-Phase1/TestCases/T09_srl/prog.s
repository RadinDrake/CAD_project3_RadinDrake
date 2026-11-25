# T09 - SRL (logical right shift by shamt) in isolation (4 nops between instructions).
# $t0 = 0x00007654, $t1 = 0xffffffff, $t2 = 0xffff8000, $t3 = 2, $t4 = 0x100, $t5 = 0x41
# Expected: $s0=00003b2a $s1=00000765 $s2=00007654 $s3=7fffffff $s4=0fffffff $s5=00000001
#           $s6=00ffff80 $s7=ffffffff $t6=00000000 $t7=00000010 $t8=00000001
        addi  $t0,$zero,0x7654   ; nop 4
        addi  $t1,$zero,-1       ; nop 4
        addi  $t2,$zero,-32768   ; nop 4
        addi  $t3,$zero,2        ; nop 4
        addi  $t4,$zero,0x100    ; nop 4
        addi  $t5,$zero,0x41     ; nop 4
        srl   $s0,$t0,1          ; nop 4     # 0x7654 >> 1
        srl   $s1,$t0,4          ; nop 4     # 0x7654 >> 4
        srl   $s2,$t0,0          ; nop 4     # 0x7654 >> 0
        srl   $s3,$t1,1          ; nop 4     # zero is shifted in (logical)
        srl   $s4,$t1,4          ; nop 4
        srl   $s5,$t1,31         ; nop 4
        srl   $s6,$t2,8          ; nop 4     # 0xffff8000 >> 8
        srl   $s7,$t1,0          ; nop 4
        srl   $t6,$t3,12         ; nop 4     # 2 >> 12 = 0
        srl   $t7,$t4,4          ; nop 4     # 0x100 >> 4 = 0x10
        srl   $t8,$t5,6          ; nop 4     # 0x41 >> 6 = 1
        halt
