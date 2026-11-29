addi $1,$0,-1
andi $2,$1,0xF0F0
ori $3,$0,0x8001
xori $4,$3,0xFFFF
slti $5,$1,0
sltiu $6,$1,0
addiu $7,$0,300
end: j end
