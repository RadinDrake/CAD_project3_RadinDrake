# CA3 Phase 2 – deliverables
- v04_original/  : code as given (with the 6 bugs)
- v04_fixed/     : corrected code (6 small edits, see logs/fix.diff)
- tests/<name>/  : program.mem, data50.mem, program.asm, expected.txt, self-checking TopPipeline_tb.v
- logs/          : results before/after, fuzz results, diff
- tools/         : python assembler + ISA reference model + random-program fuzzer (used to cross-check the RTL)

## Run (iverilog)
cd tests && bash run_all.sh ../v04_original   # before: BUG* tests FAIL
cd tests && bash run_all.sh ../v04_fixed      # after : all PASS

## Run (ModelSim) for one test, e.g. BUG1_srl
Copy v04_fixed/*.v (except TopPipeline_tb.v) + tests/BUG1_srl/{TopPipeline_tb.v,program.mem,data50.mem}
into one project folder, then:  vlog *.v ; vsim TopPipeline_tb ; add wave -r /* ; run -all
The TB prints MISMATCH lines / "RESULT ...: PASS|FAIL".
