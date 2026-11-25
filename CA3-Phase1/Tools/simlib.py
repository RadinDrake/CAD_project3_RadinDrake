#!/usr/bin/env python3
"""Helpers that run the protected processor in ModelSim and read back the three
memories that are visible in phase 1 (the `shadow_*` arrays of the test bench,
i.e. exactly what the ModelSim "Memory List" window shows).

The test bench (TopPipeline_tb.v) is used unmodified. Only `program.mem` and
`data50.mem` in the simulation directory change from test to test.
"""
import importlib.util
import os
import re
import shutil
import subprocess
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DESIGN_DIR = os.path.join(os.path.dirname(ROOT), "Versions", "31")
ASSEMBLER = os.path.join(ROOT, "Assembler", "Assembler.py")
BUILD_DIR = os.environ.get("CA3_BUILD_DIR", os.path.join(tempfile.gettempdir(), "ca3_p1_build"))
MEM_WORDS = 1024
SIM_TIMEOUT = 300  # seconds; a normal run takes about one second

_spec = importlib.util.spec_from_file_location("course_assembler", ASSEMBLER)
course_assembler = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(course_assembler)

REG_NAMES = ("zero at v0 v1 a0 a1 a2 a3 t0 t1 t2 t3 t4 t5 t6 t7 "
             "s0 s1 s2 s3 s4 s5 s6 s7 t8 t9 k0 k1 gp sp fp ra").split()


def tool(name):
    base = os.environ.get("MODELSIM_BIN")
    return os.path.join(base, name) if base else name


def assemble(text):
    """Assemble with the course assembler -> (list of words, labels)."""
    return course_assembler.assemble(text)


def compile_design(design_dir=DESIGN_DIR, force=False):
    """Compile the protected sources and the given test bench once."""
    work = os.path.join(BUILD_DIR, "work")
    if os.path.isdir(work) and not force:
        return work
    shutil.rmtree(work, ignore_errors=True)
    os.makedirs(BUILD_DIR, exist_ok=True)
    subprocess.run([tool("vlib"), work], check=True, capture_output=True, cwd=BUILD_DIR)
    srcs = sorted(f for f in os.listdir(design_dir) if f.endswith(".vp"))
    srcs.append("TopPipeline_tb.v")
    r = subprocess.run([tool("vlog"), "-work", work] + [os.path.join(design_dir, s) for s in srcs],
                       capture_output=True, text=True, cwd=BUILD_DIR)
    if r.returncode != 0 or "Errors: 0" not in r.stdout:
        raise RuntimeError("vlog failed:\n" + r.stdout + r.stderr)
    return work


def _parse_dump(path, n):
    vals = [None] * n
    with open(path) as f:
        for line in f:
            m = re.match(r"^\s*(\d+):\s*([0-9a-fA-FxXzZ]+)\s*$", line)
            if m:
                txt = m.group(2)
                vals[int(m.group(1))] = int(txt, 16) if re.fullmatch(r"[0-9a-fA-F]+", txt) else txt
    return vals


DO_FINAL = """onfinish stop
run -all
mem save -o regs.dump -f mti -data hex -addr decimal -wordsperline 1 /TopPipeline_tb/shadow_registerFile
mem save -o dmem.dump -f mti -data hex -addr decimal -wordsperline 1 /TopPipeline_tb/shadow_dmem
mem save -o imem.dump -f mti -data hex -addr decimal -wordsperline 1 /TopPipeline_tb/shadow_imem
quit -f
"""

# Samples the Register File (and a few Data Memory words) after every clock cycle.
# This is the scripted equivalent of pressing "run 10 ns" and looking at the Memory List.
DO_TRACE = """onfinish stop
set fh [open trace.txt w]
run 12 ns
for {{set i 0}} {{$i < {cycles}}} {{incr i}} {{
    run 10 ns
    puts $fh "$now [examine -radix hex /TopPipeline_tb/shadow_registerFile] MEM{watch}"
}}
close $fh
run -all
mem save -o regs.dump -f mti -data hex -addr decimal -wordsperline 1 /TopPipeline_tb/shadow_registerFile
mem save -o dmem.dump -f mti -data hex -addr decimal -wordsperline 1 /TopPipeline_tb/shadow_dmem
mem save -o imem.dump -f mti -data hex -addr decimal -wordsperline 1 /TopPipeline_tb/shadow_imem
quit -f
"""


class SimResult:
    def __init__(self, regs, dmem, imem, trace=None, transcript=""):
        self.regs, self.dmem, self.imem = regs, dmem, imem
        self.trace, self.transcript = trace, transcript


def simulate(words, data_file=None, design_dir=DESIGN_DIR, trace_cycles=0, keep_dir=None, watch=()):
    """Run one program. `words` is the machine code, `data_file` a data50.mem path.

    With trace_cycles > 0 the Register File (and the Data Memory words listed in
    `watch`, given as word indices) are sampled after every clock cycle; the samples
    are returned in SimResult.trace as (time_ns, [32 register values], [watched words]).
    """
    work = compile_design(design_dir)
    d = keep_dir or tempfile.mkdtemp(prefix="run_", dir=BUILD_DIR)
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, "program.mem"), "w") as f:
        f.write(course_assembler.to_mem(words))
    shutil.copy(data_file or os.path.join(design_dir, "data50.mem"), os.path.join(d, "data50.mem"))
    with open(os.path.join(d, "run.do"), "w") as f:
        w = "".join(f" [examine -radix hex /TopPipeline_tb/shadow_dmem({i})]" for i in watch)
        f.write(DO_TRACE.format(cycles=trace_cycles, watch=w) if trace_cycles else DO_FINAL)
    for f in ("regs.dump", "dmem.dump", "imem.dump", "trace.txt"):
        if os.path.exists(os.path.join(d, f)):
            os.remove(os.path.join(d, f))
    r = subprocess.run([tool("vsim"), "-c", "-lib", work, "TopPipeline_tb", "-do", "run.do"],
                       capture_output=True, text=True, cwd=d, timeout=SIM_TIMEOUT)
    try:
        regs = _parse_dump(os.path.join(d, "regs.dump"), 32)
        dmem = _parse_dump(os.path.join(d, "dmem.dump"), MEM_WORDS)
        imem = _parse_dump(os.path.join(d, "imem.dump"), MEM_WORDS)
    except FileNotFoundError:
        raise RuntimeError("simulation failed:\n" + r.stdout + r.stderr)
    trace = None
    if trace_cycles:
        trace = []

        def val(x):
            return int(x, 16) if re.fullmatch(r"[0-9a-fA-F]+", x) else x

        with open(os.path.join(d, "trace.txt")) as f:
            for line in f:
                left, _, right = line.partition("MEM")
                toks = left.replace("{", " ").replace("}", " ").split()
                t = int(toks[0]) // 1000  # $now is reported in ps (1ns/1ps timescale)
                trace.append((t, [val(x) for x in toks[1:33]], [val(x) for x in right.split()]))
    if not keep_dir:
        shutil.rmtree(d, ignore_errors=True)
    return SimResult(regs, dmem, imem, trace, r.stdout)


def fmt(v):
    return f"{v:08x}" if isinstance(v, int) else str(v)
