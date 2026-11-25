#!/usr/bin/env python3
"""Assemble every test case, run it on the protected processor in ModelSim and
compare the visible memories with the golden model.

    python3 run_tests.py                 # run everything in ../TestCases
    python3 run_tests.py T04 T09         # only tests whose name starts with T04 / T09

Requirements: Python 3 and ModelSim (vlib / vlog / vsim) in PATH, or the
MODELSIM_BIN environment variable pointing at its bin directory.

For every test directory the script
  * assembles prog.s with the course assembler (Assembler/Assembler.py) into program.mem,
  * simulates the *unmodified* test bench with that program.mem and data50.mem,
  * reads shadow_registerFile / shadow_dmem / shadow_imem (the Memory List arrays),
  * computes the expected final state with the golden model (mips_ref.py),
  * writes Results/<test>.txt and Results/summary.md.

A test directory may contain its own data50.mem; otherwise the original one from
the design directory is used.
"""
import os
import sys

import mips_ref
import simlib

TESTS_DIR = os.path.join(simlib.ROOT, "TestCases")
RESULTS_DIR = os.path.join(simlib.ROOT, "Results")
TRACE_LIMIT = 400
WATCH_LIMIT = 12


def reg_table(exp, got):
    out = ["  reg  name   expected  observed", "  ---  -----  --------  --------"]
    for i in range(32):
        mark = "" if exp[i] == got[i] else "   <-- MISMATCH"
        out.append(f"  {i:3d}  ${simlib.REG_NAMES[i]:<4s}  {simlib.fmt(exp[i])}  {simlib.fmt(got[i])}{mark}")
    return out


def mem_table(init, exp, got):
    out = ["  addr  word  initial   expected  observed", "  ----  ----  --------  --------  --------"]
    rows = 0
    for i in range(simlib.MEM_WORDS):
        if exp[i] != init[i] or got[i] != init[i]:
            mark = "" if exp[i] == got[i] else "   <-- MISMATCH"
            out.append(f"  {i*4:4d}  {i:4d}  {simlib.fmt(init[i])}  {simlib.fmt(exp[i])}  {simlib.fmt(got[i])}{mark}")
            rows += 1
            if rows >= 80:
                out.append("  ... (truncated)")
                break
    if rows == 0:
        out.append("  (data memory unchanged, as expected)")
    return out


def trace_lines(trace, watch):
    out = []
    prev, prev_m = [0] * 32, None
    for t, vals, mem in trace:
        ch = [f"${simlib.REG_NAMES[i]}={simlib.fmt(vals[i])}" for i in range(32) if vals[i] != prev[i]]
        if prev_m is not None:
            ch += [f"M[{w*4}]={simlib.fmt(mem[k])}" for k, w in enumerate(watch) if mem[k] != prev_m[k]]
        if ch:
            out.append(f"  t={t:5d} ns  cycle {(t - 12) // 10:4d}:  " + "  ".join(ch))
        prev, prev_m = vals, mem
    return out or ["  (nothing changed)"]


def run_test(name):
    d = os.path.join(TESTS_DIR, name)
    src = open(os.path.join(d, "prog.s")).read()
    words, labels = simlib.assemble(src)
    with open(os.path.join(d, "program.mem"), "w") as f:
        f.write(simlib.course_assembler.to_mem(words))
    data_file = os.path.join(d, "data50.mem")
    if not os.path.exists(data_file):
        data_file = os.path.join(simlib.DESIGN_DIR, "data50.mem")
    init = mips_ref.load_mem(data_file)

    ref = mips_ref.RefCPU(words, init).run()
    res = simlib.simulate(words, data_file)

    # second run: cycle-by-cycle samples of the Register File and of the interesting memory words
    cycles = min(TRACE_LIMIT, ref.steps + 12)
    watch = [i for i in range(simlib.MEM_WORDS) if ref.dmem[i] != init[i] or res.dmem[i] != init[i]][:WATCH_LIMIT]
    traced = simlib.simulate(words, data_file, trace_cycles=cycles, watch=watch)
    assert traced.regs == res.regs and traced.dmem == res.dmem

    reg_bad = [i for i in range(32) if res.regs[i] != ref.reg[i]]
    mem_bad = [i for i in range(simlib.MEM_WORDS) if res.dmem[i] != ref.dmem[i]]
    imem_ok = all(res.imem[i] == (words[i] if i < len(words) else 0) for i in range(simlib.MEM_WORDS))
    ok = not reg_bad and not mem_bad and imem_ok and ref.halted and not ref.error

    lines = [f"TEST      : {name}",
             f"RESULT    : {'PASS' if ok else 'FAIL'}",
             f"program   : {len(words)} instructions, golden model executed {ref.steps} instructions"
             f"{'' if ref.halted else ' (did NOT reach halt!)'}{' ERROR: ' + ref.error if ref.error else ''}",
             f"data file : {os.path.relpath(data_file, simlib.ROOT)}",
             f"instruction memory loaded correctly: {'yes' if imem_ok else 'NO'}",
             "", "Register File at the end of simulation (shadow_registerFile)", ""]
    lines += reg_table(ref.reg, res.regs)
    lines += ["", "Data Memory words that were (or should have been) modified (shadow_dmem)", ""]
    lines += mem_table(init, ref.dmem, res.dmem)
    lines += ["", f"Changes of the Register File / watched Data Memory words, sampled after every clock cycle "
              f"(first {cycles} cycles; cycle 0 starts when reset is released at t = 12 ns)", ""]
    lines += trace_lines(traced.trace, watch)
    os.makedirs(RESULTS_DIR, exist_ok=True)
    with open(os.path.join(RESULTS_DIR, name + ".txt"), "w") as f:
        f.write("\n".join(lines) + "\n")
    return ok, reg_bad, mem_bad, ref


def main():
    names = sorted(n for n in os.listdir(TESTS_DIR) if os.path.exists(os.path.join(TESTS_DIR, n, "prog.s")))
    if len(sys.argv) > 1:
        names = [n for n in names if any(n.startswith(p) for p in sys.argv[1:])]
    simlib.compile_design(force=True)
    summary = ["| Test | Result | Register mismatches | Memory mismatches |", "|---|---|---|---|"]
    n_fail = 0
    for n in names:
        ok, reg_bad, mem_bad, ref = run_test(n)
        n_fail += not ok
        regs = ", ".join("$" + simlib.REG_NAMES[i] for i in reg_bad) or "-"
        mems = ", ".join(f"M[{i*4}]" for i in mem_bad[:8]) + (" ..." if len(mem_bad) > 8 else "") if mem_bad else "-"
        print(f"{'PASS' if ok else 'FAIL'}  {n:34s} regs: {regs:40s} mem: {mems}")
        summary.append(f"| {n} | {'PASS' if ok else '**FAIL**'} | {regs} | {mems} |")
    print(f"\n{len(names) - n_fail} passed, {n_fail} failed, {len(names)} total")
    if len(sys.argv) == 1:
        with open(os.path.join(RESULTS_DIR, "summary.md"), "w") as f:
            f.write("\n".join(summary) + f"\n\n{len(names) - n_fail} passed, {n_fail} failed, {len(names)} total\n")


if __name__ == "__main__":
    main()
