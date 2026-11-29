addi $1,$0,0x55
sw $1,0($0)
addi $2,$0,0x66
nop
sw $2,4($0)
lw $3,0($0)
sw $3,8($0)
lw $4,4($0)
nop
sw $4,12($0)
end: j end
