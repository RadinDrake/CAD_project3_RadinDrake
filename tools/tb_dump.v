`timescale 1ns/1ps
// Testbench used for Phase-2 verification: runs N cycles then dumps register file + data memory
module TopPipeline_tb;
  reg clk = 0;
  reg rst = 1;
  reg [31:0] shadow_imem [0:1023];
  reg [31:0] shadow_dmem [0:1023];
  reg [31:0] shadow_registerFile [0:31];
  integer i;
  TopPipeline dut (.clk(clk), .rst(rst));
  always #5 clk = ~clk;
  initial begin
    #12 rst = 0;
    #(`NCYCLES*10);
    for (i=0;i<32;i=i+1)  $display("REG %0d %h", i, shadow_registerFile[i]);
    for (i=0;i<256;i=i+1) $display("MEM %0d %h", i, shadow_dmem[i]);
    $finish;
  end
endmodule
