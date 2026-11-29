lw $1,0($0)
add $2,$1,$1
lw $3,4($0)
addi $4,$3,1
lw $5,8($0)
sw $5,16($0)
lw $6,12($0)
beq $6,$6,L
addi $7,$0,1
L: addi $8,$0,5
end: j end
