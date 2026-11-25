# T16 - $zero must stay 0 whatever is written to it (no hazards: 4 nops everywhere).
# Expected: all $s registers show that $zero is still 0:
#           $s0=0 $s1=5 $s2=0 $s3=0 $s4=0 $s5=0  and M[400] = 0
        addi  $t0,$zero,5        ; nop 4
        addi  $zero,$zero,77     ; nop 4
        add   $s0,$zero,$zero    ; nop 4     # 0
        add   $zero,$t0,$t0      ; nop 4
        add   $s1,$zero,$t0      ; nop 4     # 5
        lw    $zero,4($zero)     ; nop 4     # load into $zero
        or    $s2,$zero,$zero    ; nop 4     # 0
        sll   $zero,$t0,3        ; nop 4
        sub   $s3,$zero,$zero    ; nop 4     # 0
        ori   $zero,$zero,0xffff ; nop 4
        slt   $s4,$zero,$zero    ; nop 4     # 0
        nor   $zero,$zero,$zero  ; nop 4
        sw    $zero,400($zero)   ; nop 4     # M[400] = 0
        lw    $s5,400($zero)     ; nop 4     # 0
        halt
