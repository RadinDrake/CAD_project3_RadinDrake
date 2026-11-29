addi $1,$0,3
addi $2,$0,3
beq $1,$2,A
addi $5,$0,1
A: bne $1,$2,B
addi $6,$0,2
B: addi $3,$0,0
bne $1,$3,C
addi $7,$0,3
C: add $4,$1,$2
beq $4,$1,D
addi $8,$0,4
D: addi $9,$0,5
end: j end
