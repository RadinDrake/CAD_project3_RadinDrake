#!/usr/bin/env python3
"""Random differential testing (supplementary check, not one of the directed tests).

Random programs are run on the protected processor and on a copy of the golden model in
which the six wrong behaviours described in the report are emulated on purpose
(class BuggyRef). If the final Register File and Data Memory are identical for every
random program, the six descriptions explain everything that can be observed, i.e. no
seventh difference is left. Only the Memory-List data of the unmodified testbench is used.

usage: random_check.py <first seed> <count> [features] [loaduse] [plain]
   features : comma separated list of lui,srl,jalr,loops  ("-" for none)
   loaduse  : allow an instruction that uses the loaded register right after LW
   plain    : compare against the correct golden model instead (shows how many of the
              random programs are affected by the bugs)
example: MODELSIM_BIN=... python3 random_check.py 1 300 lui,srl,jalr,loops loaduse
"""
import os
import random
import sys

import mips_ref
import simlib

R = simlib.REG_NAMES
PTR = {28: 1200, 29: 2800}  # $gp, $sp hold valid data pointers, never overwritten


class BuggyRef(mips_ref.RefCPU):
    """Golden model + emulation of the six identified bugs (names in `known`):
       lui   - LUI writes the immediate without shifting it
       srl   - SRL / SRLV shift the "amount" operand by the low 5 bits of rt
       jalr  - JALR jumps but writes no link value
       stall - the instruction after a load-use consumer is dropped
       wpsw  - SW right after a taken branch writes M[0] = 0
       wpj   - J / JAL / JR / JALR right after a taken branch still redirects the PC
    """
    known = set()

    @staticmethod
    def _uses_rt(w):
        op = w >> 26
        return op in (0x00, 0x2B, 0x04, 0x05)

    def step(self):
        pc = self.pc
        w = self.imem[pc >> 2]
        op, fn = w >> 26, w & 63
        rs, rt, rd, sh = (w >> 21) & 31, (w >> 16) & 31, (w >> 11) & 31, (w >> 6) & 31
        drop = False
        if "stall" in self.known and getattr(self, "prev_load", None) is not None:
            x = self.prev_load
            if rs == x or (rt == x and self._uses_rt(w)):
                drop = True
        self.prev_load = rt if op == 0x23 else None
        if "lui" in self.known and op == 0x0F:
            self._wr(rt, w & 0xFFFF); self.pc = pc + 4; self.steps += 1
        elif "srl" in self.known and op == 0 and fn in (0x02, 0x06):
            a = sh if fn == 0x02 else self.reg[rs]
            self._wr(rd, a >> (self.reg[rt] & 31)); self.pc = pc + 4; self.steps += 1
        elif "jalr" in self.known and op == 0 and fn == 0x09:
            self.pc = self.reg[rs]; self.steps += 1
        else:
            super().step()
        seq = (pc + 4) & 0xFFFFFFFF
        taken_branch = op in (4, 5) and self.pc != seq
        if op in (4, 5) and not taken_branch:
            # branch to pc+4 (offset 0) that is "taken" is indistinguishable here; check condition
            cond = (self.reg[rs] == self.reg[rt]) if op == 4 else (self.reg[rs] != self.reg[rt])
            taken_branch = cond
        w1_pc = seq + (4 if drop else 0)
        if taken_branch:
            w1 = self.imem[(w1_pc >> 2) & 1023]
            o1, f1 = w1 >> 26, w1 & 63
            if "wpsw" in self.known and o1 == 0x2B:
                self.dmem[0] = 0
            if "wpj" in self.known:
                if o1 in (2, 3):
                    self.pc = ((w1_pc + 4) & 0xF0000000) | ((w1 & 0x3FFFFFF) << 2)
                elif o1 == 0 and f1 in (8, 9):
                    self.pc = self.reg[(w1 >> 21) & 31]
            self.prev_load = None
        elif drop and self.pc == seq:
            self.pc = seq + 4
            self.prev_load = None


def gen(rng, n=120, allow=None, loaduse=False):
    allow = allow or {}
    lines = []
    lines.append(f"addi $gp,$zero,{PTR[28]}")
    lines.append(f"addi $sp,$zero,{PTR[29]}")
    wr = [r for r in range(1, 32) if r not in PTR]
    for r in rng.sample(wr, 10):
        lines.append(f"addi ${R[r]},$zero,{rng.choice([0,1,2,3,-1,-2,5,7,rng.randint(-32768,32767)])}")
    for r in rng.sample(wr, 6):
        hi = rng.choice([0x7fff, -32768, -1, 0x1234, rng.randint(-32768, 32767)])
        lines.append(f"addi ${R[r]},$zero,{hi}")
        lines.append(f"sll ${R[r]},${R[r]},16")
        lines.append(f"ori ${R[r]},${R[r]},{rng.choice([0, 0xffff, 1, rng.randint(0, 0xffff)])}")
    nlab = 0
    loop_open = None
    pending = []  # (position_to_place, label)
    last_load = None
    i = 0
    hot = wr[:]
    while i < n:
        # place labels
        for p, lab in list(pending):
            if p <= i:
                lines.append(f"{lab}:")
                pending.remove((p, lab))
        # prefer recently written registers to create hazards
        def src():
            return rng.choice(hot[-4:]) if rng.random() < 0.6 else rng.randint(0, 31)
        def dst():
            d = rng.choice(wr) if rng.random() < 0.95 else 0
            return d
        if allow.get("loops") and loop_open is None and not pending and rng.random() < 0.04:
            nlab += 1
            cnt = rng.choice([27, 30])   # $k1 / $fp are loop counters
            wr2 = [r for r in wr if r not in (27, 30)]
            lines.append(f"addi ${R[cnt]},$zero,{rng.randint(1,4)}")
            lines.append(f"LP{nlab}:")
            loop_open = (i + rng.randint(2, 8), f"LP{nlab}", cnt, wr)
            wr = wr2
            i += 1
            continue
        if loop_open is not None and i >= loop_open[0] and not pending:
            _, lab, cnt, wr_old = loop_open
            lines.append(f"addi ${R[cnt]},${R[cnt]},-1")
            for _ in range(rng.choice([0, 0, 1, 2])):
                lines.append("nop")
            lines.append(f"bne ${R[cnt]},$zero,{lab}")
            wr = wr_old
            loop_open = None
            i += 2
            continue
        k = rng.random()
        ins = None
        d = None
        fields = set()
        if k < 0.30:
            op = rng.choice(["add", "addu", "sub", "subu", "and", "or", "xor", "nor", "slt", "sltu"])
            d, a, b = dst(), src(), src()
            ins = f"{op} ${R[d]},${R[a]},${R[b]}"; fields = {a, b}
        elif k < 0.50:
            op = rng.choice(["addi", "addiu", "slti", "sltiu", "andi", "ori", "xori"])
            d, a = dst(), src()
            imm = rng.choice([0, 1, -1, 0x7fff, -32768, rng.randint(-32768, 32767)])
            if op in ("andi", "ori", "xori"):
                imm &= 0xFFFF
            ins = f"{op} ${R[d]},${R[a]},{imm}"; fields = {a, d}
        elif k < 0.60:
            ops = ["sll", "sra"] + (["srl"] if allow.get("srl") else [])
            op = rng.choice(ops)
            d, a = dst(), src()
            ins = f"{op} ${R[d]},${R[a]},{rng.randint(0,31)}"; fields = {a, 0}
        elif k < 0.67:
            ops = ["sllv", "srav"] + (["srlv"] if allow.get("srl") else [])
            op = rng.choice(ops)
            d, a, b = dst(), src(), src()
            ins = f"{op} ${R[d]},${R[a]},${R[b]}"; fields = {a, b}
        elif k < 0.70 and allow.get("lui"):
            d = dst()
            ins = f"lui ${R[d]},{rng.randint(0,0xffff)}"; fields = {d, 0}
        elif k < 0.80:
            base = rng.choice([0, 28, 29])
            lo = -PTR.get(base, 0)
            off = rng.randrange(lo, lo + 4096, 4)
            if rng.random() < 0.5:
                off = rng.randrange(max(lo, -200), min(lo + 4096, 200), 4) if base else rng.randrange(0, 400, 4)
            d = rng.choice(wr)
            ins = f"lw ${R[d]},{off}(${R[base]})"; fields = {base}
            lines.append(ins); i += 1
            hot.append(d)
            if not loaduse:
                lines.append("nop"); i += 1
            continue
        elif k < 0.88:
            base = rng.choice([0, 28, 29])
            lo = -PTR.get(base, 0)
            off = rng.randrange(lo, lo + 4096, 4)
            a = src()
            ins = f"sw ${R[a]},{off}(${R[base]})"; fields = {a, base}
        elif k < 0.95:
            op = rng.choice(["beq", "bne"])
            a, b = src(), src()
            if rng.random() < 0.3:
                b = a
            nlab += 1
            lab = f"L{nlab}"
            pending.append((i + rng.randint(1, 5), lab))
            ins = f"{op} ${R[a]},${R[b]},{lab}"; fields = {a, b}
        elif k < 0.97:
            nlab += 1
            lab = f"L{nlab}"
            pending.append((i + rng.randint(1, 5), lab))
            ins = f"{rng.choice(['j','jal'])} {lab}"
        else:
            nlab += 1
            lab = f"L{nlab}"
            pending.append((i + rng.randint(3, 6), lab))
            t = rng.choice([1, 2, 3, 8])  # scratch reg
            lines.append(f"addi ${R[t]},$zero,{lab}"); i += 1
            for _ in range(rng.randint(0, 2)):
                lines.append("nop"); i += 1
            if allow.get("jalr") and rng.random() < 0.5:
                d = dst()
                ins = f"jalr ${R[d]},${R[t]}"
            else:
                ins = f"jr ${R[t]}"
        lines.append(ins); i += 1
        if d:
            hot.append(d)
    for p, lab in pending:
        lines.append(f"{lab}:")
    if loop_open is not None:
        _, lab, cnt, wr_old = loop_open
        lines.append(f"addi ${R[cnt]},${R[cnt]},-1")
        lines.append(f"bne ${R[cnt]},$zero,{lab}")
    lines.append("nop 4")
    lines.append("halt")
    return "\n".join(lines) + "\n"


def check(text, known=()):
    words, _ = simlib.assemble(text)
    dfile = os.path.join(simlib.DESIGN_DIR, "data50.mem")
    BuggyRef.known = set(known)
    ref = BuggyRef(words, mips_ref.load_mem(dfile))
    try:
        ref.run(max_steps=4000)
    except Exception as e:
        ref.error = repr(e)
    if ref.error or not ref.halted:
        return None, ref, None
    res = simlib.simulate(words, dfile)
    diffs = [("r", i, ref.reg[i], res.regs[i]) for i in range(32) if res.regs[i] != ref.reg[i]]
    diffs += [("m", i, ref.dmem[i], res.dmem[i]) for i in range(1024) if res.dmem[i] != ref.dmem[i]]
    return diffs, ref, res


if __name__ == "__main__":
    seed0, cnt = int(sys.argv[1]), int(sys.argv[2])
    allow = {k: True for k in sys.argv[3].split(",")} if len(sys.argv) > 3 and sys.argv[3] != "-" else {}
    loaduse = "loaduse" in sys.argv[4:]
    known = () if "plain" in sys.argv[4:] else ("lui", "srl", "jalr", "stall", "wpsw", "wpj")
    bad = invalid = 0
    for s in range(seed0, seed0 + cnt):
        rng = random.Random(s)
        text = gen(rng, n=rng.choice([40, 80, 150]), allow=allow, loaduse=loaduse)
        diffs, ref, res = check(text, known)
        if diffs is None:      # the random program does not terminate / leaves the memories: skipped
            invalid += 1
            continue
        if diffs:
            bad += 1
            if known:
                os.makedirs(simlib.BUILD_DIR, exist_ok=True)
                open(os.path.join(simlib.BUILD_DIR, f"random_{s}.s"), "w").write(text)
                print(f"seed {s}: MISMATCH {len(diffs)} diffs, e.g. "
                      f"{[(k, i, hex(e), simlib.fmt(g)) for k, i, e, g in diffs[:4]]}", flush=True)
    print(f"seeds {seed0}..{seed0 + cnt - 1}: {cnt - invalid} programs simulated, {bad} differ from "
          f"{'the model with the six bugs' if known else 'the correct golden model'}, "
          f"{invalid} skipped (not terminating)")
