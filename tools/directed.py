from mips import *
END=['end: j end']
T={}
# --- one directed test for every suspected bug -------------------------------------------
T['BUG1_srl']=["addi $1,$0,-16","addi $2,$0,4","srl $3,$1,4","srlv $4,$1,$2","addi $5,$0,0x40","srl $6,$5,3","sra $7,$1,2","sll $8,$5,2"]
T['BUG2_lui']=["lui $1,0x1234","ori $1,$1,0x5678","lui $2,0xFFFF","lui $3,1"]
T['BUG3_jalr']=["addi $2,$0,16","jalr $31,$2","addi $5,$0,99","addi $6,$0,98","add $8,$31,$0","addi $3,$0,32","jalr $9,$3","addi $7,$0,77"]
T['BUG4_loaduse_stall']=["lw $1,0($0)","add $2,$1,$1","lw $3,4($0)","addi $4,$3,1","lw $5,8($0)","sw $5,16($0)","lw $6,12($0)","beq $6,$6,L","addi $7,$0,1","L: addi $8,$0,5"]
T['BUG5_store_after_taken_branch']=["addi $1,$0,5","addi $2,$0,5","beq $1,$2,L","sw $1,0($0)","sw $1,4($0)","L: addi $3,$0,1","bne $1,$0,M","sw $1,8($0)","addi $9,$0,9","M: addi $4,$0,2"]
T['BUG6_branch_then_jump']=["addi $1,$0,1","beq $1,$1,L","j W","nop","W: addi $5,$0,111","L: addi $6,$0,222","bne $1,$0,L2","jal W2","W2: addi $7,$0,333","L2: addi $8,$0,444"]
T['BUG6b_branch_then_jr']=["addi $1,$0,1","addi $2,$0,36","beq $1,$1,L","jr $2","addi $5,$0,1","addi $5,$0,2","addi $5,$0,3","addi $5,$0,4","L: addi $6,$0,222"]
D={0:0x11,1:0x22,2:0x33,3:0x44}
if __name__=='__main__':
    import sys
    vd=sys.argv[1]
    for n,p in T.items():
        ok,e=check(vd,p+END,D,n)
        print(('PASS ' if ok else 'FAIL ')+n)
        if not ok:
            for x in (e if isinstance(e,list) else [e])[:8]: print('     ',x)
