addi $1,$0,5
addi $2,$0,5
beq $1,$2,L
sw $1,0($0)
sw $1,4($0)
L: addi $3,$0,1
bne $1,$0,M
sw $1,8($0)
addi $9,$0,9
M: addi $4,$0,2
end: j end
