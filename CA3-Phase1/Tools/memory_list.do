# Manual check of one test in the ModelSim GUI (the testbench is used unmodified).
#
#   1. copy  TestCases/<test>/program.mem  next to the design files (Versions/31)
#      (data50.mem stays the original one)
#   2. in the ModelSim transcript:
#         cd <...>/Versions/31
#         do <...>/CA3-Phase1/Tools/memory_list.do
#
# The simulation runs until the $finish of the testbench and the three memories of the
# Memory List are opened: Instruction Memory, Data Memory and Register File.
# (addresses shown by ModelSim are word indices: Data Memory word i = byte address 4*i)

if {![file exists work]} { vlib work }
vlog -quiet *.vp TopPipeline_tb.v
vsim -quiet work.TopPipeline_tb
onfinish stop
run -all
view memory
add mem /TopPipeline_tb/shadow_imem         -a decimal -d hex -wo 4
add mem /TopPipeline_tb/shadow_dmem         -a decimal -d hex -wo 4
add mem /TopPipeline_tb/shadow_registerFile -a decimal -d hex -wo 4

# To watch a register change cycle by cycle instead, replace "run -all" by:
#     run 12 ns        (reset is released)
#     run 10 ns        (one clock cycle; repeat and watch shadow_registerFile)
