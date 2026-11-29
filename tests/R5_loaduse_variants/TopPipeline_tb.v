`timescale 1ns/1ps
// Self-checking testbench for test 'R5_loaduse_variants'.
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
    expR[0] = 32'h00000000;
    expR[1] = 32'h00000011;
    expR[2] = 32'h00000011;
    expR[3] = 32'h00000022;
    expR[4] = 32'h00000022;
    expR[5] = 32'h00000033;
    expR[6] = 32'h00000044;
    expR[7] = 32'h00000011;
    expR[8] = 32'h00000022;
    expR[9] = 32'h00000000;
    expR[10] = 32'h00000000;
    expR[11] = 32'h00000003;
    expR[12] = 32'h00000000;
    expR[13] = 32'h00000000;
    expR[14] = 32'h00000000;
    expR[15] = 32'h00000000;
    expR[16] = 32'h00000000;
    expR[17] = 32'h00000000;
    expR[18] = 32'h00000000;
    expR[19] = 32'h00000000;
    expR[20] = 32'h00000000;
    expR[21] = 32'h00000000;
    expR[22] = 32'h00000000;
    expR[23] = 32'h00000000;
    expR[24] = 32'h00000000;
    expR[25] = 32'h00000000;
    expR[26] = 32'h00000000;
    expR[27] = 32'h00000000;
    expR[28] = 32'h00000000;
    expR[29] = 32'h00000000;
    expR[30] = 32'h00000000;
    expR[31] = 32'h00000000;
    expM[0] = 32'h00000011;
    expM[1] = 32'h00000022;
    expM[2] = 32'h00000033;
    expM[3] = 32'h00000044;
    expM[5] = 32'h00000033;
    expM[6] = 32'h00000044;
    errors = 0;
    #12 rst = 0;
    #(296*10);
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
    if (errors==0) $display("RESULT R5_loaduse_variants: PASS");
    else           $display("RESULT R5_loaduse_variants: FAIL (%0d mismatches)", errors);
    $finish;
  end
endmodule
