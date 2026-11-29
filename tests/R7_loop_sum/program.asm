addi $1,$0,5
addi $2,$0,0
L: add $2,$2,$1
addi $1,$1,-1
bne $1,$0,L
sw $2,0($0)
end: j end
