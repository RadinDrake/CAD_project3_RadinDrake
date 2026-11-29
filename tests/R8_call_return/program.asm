addi $4,$0,6
jal F
sw $2,4($0)
j E2
F: sll $2,$4,1
addi $2,$2,1
jr $31
E2: addi $9,$0,1
end: j end
