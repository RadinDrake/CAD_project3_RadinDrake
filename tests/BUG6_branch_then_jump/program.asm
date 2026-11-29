addi $1,$0,1
beq $1,$1,L
j W
nop
W: addi $5,$0,111
L: addi $6,$0,222
bne $1,$0,L2
jal W2
W2: addi $7,$0,333
L2: addi $8,$0,444
end: j end
