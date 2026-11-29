addi $1,$0,0x81
addi $2,$0,3
sll $3,$1,4
sllv $4,$1,$2
sra $5,$3,2
srav $6,$1,$2
lui $7,0x8000
sra $8,$7,4
srl $9,$7,4
srlv $10,$7,$2
end: j end
