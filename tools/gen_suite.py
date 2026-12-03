import os,shutil,sys
from mips import *
from directed import T as BUG, D
OUT=sys.argv[1] if len(sys.argv)>1 else 'out_suite'
shutil.rmtree(OUT,ignore_errors=True)
os.makedirs(OUT+'/tests'); 
shutil.copytree('v04_original',OUT+'/v04_original'); shutil.copytree('v04_fixed',OUT+'/v04_fixed')
END=['end: j end']
REG={}
REG['R1_alu_rtype']=["addi $1,$0,100","addi $2,$0,-7","add $3,$1,$2","sub $4,$1,$2","and $5,$1,$2","or $6,$1,$2","xor $7,$1,$2","nor $8,$1,$2","slt $9,$2,$1","sltu $10,$2,$1","addu $11,$1,$2","subu $12,$1,$2"]
REG['R2_imm_ops']=["addi $1,$0,-1","andi $2,$1,0xF0F0","ori $3,$0,0x8001","xori $4,$3,0xFFFF","slti $5,$1,0","sltiu $6,$1,0","addiu $7,$0,300"]
REG['R3_shifts']=["addi $1,$0,0x81","addi $2,$0,3","sll $3,$1,4","sllv $4,$1,$2","sra $5,$3,2","srav $6,$1,$2","lui $7,0x8000","sra $8,$7,4","srl $9,$7,4","srlv $10,$7,$2"]
REG['R4_forwarding_EX_MEM_WB']=["addi $1,$0,1","add $2,$1,$1","add $3,$2,$1","add $4,$3,$2","add $5,$4,$3","sub $6,$5,$1","sw $6,0($0)","lw $7,0($0)","nop","add $8,$7,$7"]
REG['R5_loaduse_variants']=["lw $1,0($0)","add $2,$1,$0","lw $3,4($0)","add $4,$0,$3","lw $5,8($0)","sw $5,20($0)","lw $6,12($0)","sw $0,24($6)" if False else "sw $6,24($0)","lw $7,0($0)","beq $7,$7,L","addi $9,$0,1","L: lw $8,4($0)","bne $8,$0,M","addi $10,$0,1","M: addi $11,$0,3"]
REG['R6_branches']=["addi $1,$0,3","addi $2,$0,3","beq $1,$2,A","addi $5,$0,1","A: bne $1,$2,B","addi $6,$0,2","B: addi $3,$0,0","bne $1,$3,C","addi $7,$0,3","C: add $4,$1,$2","beq $4,$1,D","addi $8,$0,4","D: addi $9,$0,5"]
REG['R7_loop_sum']=["addi $1,$0,5","addi $2,$0,0","L: add $2,$2,$1","addi $1,$1,-1","bne $1,$0,L","sw $2,0($0)"]
REG['R8_call_return']=["addi $4,$0,6","jal F","sw $2,4($0)","j E2","F: sll $2,$4,1","addi $2,$2,1","jr $31","E2: addi $9,$0,1"]
REG['R9_jr_forwarding']=["addi $2,$0,16","jr $2","addi $5,$0,1","addi $5,$0,2","addi $6,$0,3","lw $3,0($0)","addi $3,$0,28","jr $3","addi $7,$0,7","addi $8,$0,8"]
REG['R10_store_data_forward']=["addi $1,$0,0x55","sw $1,0($0)","addi $2,$0,0x66","nop","sw $2,4($0)","lw $3,0($0)","sw $3,8($0)","lw $4,4($0)","nop","sw $4,12($0)"]
ALL=dict(BUG); ALL.update(REG)
def hexl(w): return '\n'.join(f'{x:08x}' for x in w)+'\n'
logs=[]
def tb_text(name,R,mem,n):
    exp=''.join(f"    expR[{i}] = 32'h{R[i]:08x};\n" for i in range(32))
    expm=''.join(f"    expM[{k}] = 32'h{v:08x};\n" for k,v in sorted(mem.items()) if v)
    return f"""`timescale 1ns/1ps
// Self-checking testbench for test '{name}'.
// Same hierarchy names as the project TB (shadow_* arrays are written by the DUT modules).
module TopPipeline_tb;
  reg clk = 0;
  reg rst = 1;
  reg [31:0] shadow_imem [0:1023];
  reg [31:0] shadow_dmem [0:1023];
  reg [31:0] shadow_registerFile [0:31];
  reg [31:0] expR [0:31];
  reg [31:0] expM [0:63];
  integer i, errors;
  TopPipeline dut (.clk(clk), .rst(rst));
  always #5 clk = ~clk;
  initial begin
    for (i=0;i<64;i=i+1) expM[i] = 32'h0;
{exp}{expm}    errors = 0;
    #12 rst = 0;
    #({n}*10);
    for (i=1;i<32;i=i+1)
      if (shadow_registerFile[i] !== expR[i]) begin
        $display("MISMATCH  $%0d : expected %h  actual %h", i, expR[i], shadow_registerFile[i]);
        errors = errors + 1;
      end
    for (i=0;i<64;i=i+1)
      if (shadow_dmem[i] !== expM[i]) begin
        $display("MISMATCH  mem[%0d] : expected %h  actual %h", i, expM[i], shadow_dmem[i]);
        errors = errors + 1;
      end
    if (errors==0) $display("RESULT {name}: PASS");
    else           $display("RESULT {name}: FAIL (%0d mismatches)", errors);
    $finish;
  end
endmodule
"""
for name,prog in ALL.items():
    lines=prog+END; words,p=assemble(lines); R,mem=simulate(p,D); n=len(p)*6+200
    d=f'{OUT}/tests/{name}'; os.makedirs(d)
    open(f'{d}/program.mem','w').write(hexl(words))
    open(f'{d}/data50.mem','w').write(hexl([D.get(i,0) for i in range(max(D)+1)]))
    open(f'{d}/program.asm','w').write('\n'.join(lines)+'\n')
    open(f'{d}/TopPipeline_tb.v','w').write(tb_text(name,R,mem,n))
    open(f'{d}/expected.txt','w').write('\n'.join([f'${i} = {R[i]:08x}' for i in range(1,32) if R[i]]+[f'mem[{k}] = {v:08x}' for k,v in sorted(mem.items()) if v])+'\n')
# runner script
open(OUT+'/tests/run_all.sh','w').write('''#!/bin/bash
# usage: ./run_all.sh <v04_original|v04_fixed>      (needs iverilog; for ModelSim see README)
V=${1:-../v04_fixed}
for t in */ ; do
  t=${t%/}; [ -f "$t/TopPipeline_tb.v" ] || continue
  rm -rf /tmp/sim_$t; mkdir /tmp/sim_$t; cp $t/*.mem /tmp/sim_$t/
  SRC=$(ls $V/*.v | grep -v TopPipeline_tb.v)
  iverilog -g2005 -o /tmp/sim_$t/a.out $t/TopPipeline_tb.v $SRC && (cd /tmp/sim_$t && vvp a.out | grep -E "MISMATCH|RESULT")
done
''')
os.chmod(OUT+'/tests/run_all.sh',0o755)
print(len(ALL),'tests generated')
