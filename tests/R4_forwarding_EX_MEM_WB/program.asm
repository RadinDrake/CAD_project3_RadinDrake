addi $1,$0,1
add $2,$1,$1
add $3,$2,$1
add $4,$3,$2
add $5,$4,$3
sub $6,$5,$1
sw $6,0($0)
lw $7,0($0)
nop
add $8,$7,$7
end: j end
