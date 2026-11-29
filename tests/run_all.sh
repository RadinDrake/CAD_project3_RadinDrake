#!/bin/bash
# usage: bash run_all.sh <v04_original|v04_fixed>      (needs iverilog; for ModelSim see README)
V=${1:-../v04_fixed}
for t in */ ; do
  t=${t%/}; [ -f "$t/TopPipeline_tb.v" ] || continue
  rm -rf /tmp/sim_$t; mkdir /tmp/sim_$t; cp $t/*.mem /tmp/sim_$t/
  SRC=$(ls $V/*.v | grep -v TopPipeline_tb.v)
  iverilog -g2005 -o /tmp/sim_$t/a.out $t/TopPipeline_tb.v $SRC && (cd /tmp/sim_$t && vvp a.out | grep -E "MISMATCH|RESULT")
done
