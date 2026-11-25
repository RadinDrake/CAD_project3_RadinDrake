# T12 - LW / SW in isolation (4 nops between instructions).
# Uses the original data50.mem: M[0]=0x22 M[4]=0x07 M[16]=0x05 M[196]=0x0d M[200]=0 M[388]=0x07 M[408]=0x18
# Expected registers: $s0=00000022 $s1=00000007 $s2=0000000d $s3=00000000 $s4=00000005
#                     $s5=00000123 $s6=fffffffb $s7=fffffffb $t4=00000198 $t5=00000000 $t6=00000007 $t7=00000018
# Expected memory   : M[0]=0 M[400]=00000123 M[404]=fffffffb M[408]=00000190 M[4092]=00000198
        addi  $t0,$zero,0x123    ; nop 4
        addi  $t1,$zero,-5       ; nop 4
        addi  $t2,$zero,400      ; nop 4
        addi  $t3,$zero,408      ; nop 4
        lw    $s0,0($zero)       ; nop 4
        lw    $s1,4($zero)       ; nop 4
        lw    $s2,196($zero)     ; nop 4     # last initialised word of the first block
        lw    $s3,-200($t2)      ; nop 4     # negative offset: M[200]
        lw    $s4,-392($t3)      ; nop 4     # M[16]
        lw    $t6,-12($t2)       ; nop 4     # M[388] = 7
        lw    $t7,0($t3)         ; nop 4     # M[408] = 0x18 (before it is overwritten)
        sw    $t0,400($zero)     ; nop 4
        sw    $t1,4($t2)         ; nop 4     # M[404]
        sw    $t2,0($t3)         ; nop 4     # M[408]
        sw    $t3,4092($zero)    ; nop 4     # last word of the memory
        lw    $s5,400($zero)     ; nop 4     # read back
        lw    $s6,404($zero)     ; nop 4
        lw    $s7,-4($t3)        ; nop 4
        lw    $t4,4092($zero)    ; nop 4
        sw    $zero,0($zero)     ; nop 4     # store the value of $zero
        lw    $t5,0($zero)       ; nop 4
        halt
