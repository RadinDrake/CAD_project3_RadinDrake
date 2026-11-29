import sys,shutil,re
def patch(path,old,new):
    s=open(path).read(); assert s.count(old)==1,(path,old); open(path,'w').write(s.replace(old,new))
FIX={
 1:("ALU.v","`EXE_SRL: aluOut = val1 >> val2[4:0];","`EXE_SRL: aluOut = val2 >> val1[4:0];"),
 2:("Controller.v","""      `OPC_LUI: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 0;
        EXE_CMD  = `EXE_ADD;""","""      `OPC_LUI: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 0;
        EXE_CMD  = `EXE_LUI;"""),
 3:("Controller.v","""            RegWrite = 1;  // write PC+4 to rd
            RegDst = 2'b00;""","""            RegWrite = 1;  // write PC+4 to rd
            RegDst = 2'b01;"""),
 4:("HazardUnit.v","assign stall_if = 1'b0;","assign stall_if = load_use_hazard ? 1'b1 : 1'b0;"),
 5:("TopPipeline.v","""  ) ID_EXE_MEMW (
      .clk(clk),
      .rst(rst),
      .flush(1'b0),""","""  ) ID_EXE_MEMW (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),"""),
 6:("TopPipeline.v","""  assign if_pc_load   = exe_branch_taken | id_jump_go;
  assign if_pc_target = (id_jump_go) ? id_pc_target : exe_branch_target;""","""  assign if_pc_load   = exe_branch_taken | id_jump_go;
  assign if_pc_target = (exe_branch_taken) ? exe_branch_target : id_pc_target;"""),
}
if __name__=='__main__':
    out=sys.argv[1]; nums=[int(x) for x in sys.argv[2:]]
    shutil.rmtree(out,ignore_errors=True); shutil.copytree('v04_original',out)
    for n in nums:
        f,o,nw=FIX[n]; patch(f'{out}/{f}',o,nw)
