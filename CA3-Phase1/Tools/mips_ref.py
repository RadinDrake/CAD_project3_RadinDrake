#!/usr/bin/env python3
"""Golden (reference) model of the course MIPS processor.

It is an instruction-level simulator that follows the behaviour described in the
project statement (CA3-Phase1.pdf) exactly:

  * PC and all registers start at zero, $zero is hard-wired to zero.
  * No exceptions, overflow is ignored.
  * Separate instruction / data memories, 1024 words each, byte addressed.
  * Data memory is initialised from data50.mem, missing words are zero.
  * `halt` is `j <self>`; the model stops as soon as it sees a jump to itself.

It is used to compute the *expected* final Register File / Data Memory of every
test program so that it can be compared with what ModelSim reports.
"""

MASK = 0xFFFFFFFF
MEM_WORDS = 1024


def sext16(v):
    v &= 0xFFFF
    return v - 0x10000 if v & 0x8000 else v


def signed(v):
    v &= MASK
    return v - (1 << 32) if v & 0x80000000 else v


def load_mem(path, words=MEM_WORDS):
    mem = [0] * words
    i = 0
    with open(path) as f:
        for line in f:
            line = line.split("//")[0].strip()
            if not line:
                continue
            mem[i] = int(line, 16) & MASK
            i += 1
    return mem


class Trace:
    """One executed instruction (used for the per-test listings in the report)."""

    def __init__(self, pc, word, text):
        self.pc, self.word, self.text = pc, word, text


class RefCPU:
    def __init__(self, imem, dmem):
        self.imem = list(imem) + [0] * (MEM_WORDS - len(imem))
        self.dmem = list(dmem) + [0] * (MEM_WORDS - len(dmem))
        self.reg = [0] * 32
        self.pc = 0
        self.halted = False
        self.steps = 0
        self.error = None

    def _wr(self, r, v):
        if r != 0:
            self.reg[r] = v & MASK

    def _dm_index(self, addr):
        addr &= MASK
        if addr & 3 or (addr >> 2) >= MEM_WORDS:
            raise RuntimeError(f"undefined data address 0x{addr:08x} at pc=0x{self.pc:x}")
        return addr >> 2

    def step(self):
        pc = self.pc
        if pc & 3 or (pc >> 2) >= MEM_WORDS:
            raise RuntimeError(f"undefined pc 0x{pc:08x}")
        w = self.imem[pc >> 2]
        op = w >> 26
        rs, rt, rd = (w >> 21) & 31, (w >> 16) & 31, (w >> 11) & 31
        sh, fn = (w >> 6) & 31, w & 63
        imm = w & 0xFFFF
        simm = sext16(imm)
        R = self.reg
        npc = (pc + 4) & MASK

        if op == 0:
            a, b = R[rs], R[rt]
            if fn == 0x00:
                self._wr(rd, b << sh)
            elif fn == 0x02:
                self._wr(rd, b >> sh)
            elif fn == 0x03:
                self._wr(rd, signed(b) >> sh)
            elif fn == 0x04:
                self._wr(rd, b << (a & 31))
            elif fn == 0x06:
                self._wr(rd, b >> (a & 31))
            elif fn == 0x07:
                self._wr(rd, signed(b) >> (a & 31))
            elif fn == 0x08:
                npc = a
            elif fn == 0x09:
                self._wr(rd, pc + 4)
                npc = a
            elif fn in (0x20, 0x21):
                self._wr(rd, a + b)
            elif fn in (0x22, 0x23):
                self._wr(rd, a - b)
            elif fn == 0x24:
                self._wr(rd, a & b)
            elif fn == 0x25:
                self._wr(rd, a | b)
            elif fn == 0x26:
                self._wr(rd, a ^ b)
            elif fn == 0x27:
                self._wr(rd, ~(a | b))
            elif fn == 0x2A:
                self._wr(rd, int(signed(a) < signed(b)))
            elif fn == 0x2B:
                self._wr(rd, int(a < b))
            else:
                raise RuntimeError(f"unsupported funct 0x{fn:02x} at pc=0x{pc:x}")
        elif op == 0x02:
            target = (npc & 0xF0000000) | ((w & 0x3FFFFFF) << 2)
            if target == pc:
                self.halted = True
            npc = target
        elif op == 0x03:
            self._wr(31, pc + 4)
            npc = (npc & 0xF0000000) | ((w & 0x3FFFFFF) << 2)
        elif op == 0x04:
            if R[rs] == R[rt]:
                npc = (pc + 4 + (simm << 2)) & MASK
        elif op == 0x05:
            if R[rs] != R[rt]:
                npc = (pc + 4 + (simm << 2)) & MASK
        elif op in (0x08, 0x09):
            self._wr(rt, R[rs] + simm)
        elif op == 0x0A:
            self._wr(rt, int(signed(R[rs]) < simm))
        elif op == 0x0B:
            self._wr(rt, int(R[rs] < (simm & MASK)))
        elif op == 0x0C:
            self._wr(rt, R[rs] & imm)
        elif op == 0x0D:
            self._wr(rt, R[rs] | imm)
        elif op == 0x0E:
            self._wr(rt, R[rs] ^ imm)
        elif op == 0x0F:
            self._wr(rt, imm << 16)
        elif op == 0x23:
            self._wr(rt, self.dmem[self._dm_index(R[rs] + simm)])
        elif op == 0x2B:
            self.dmem[self._dm_index(R[rs] + simm)] = R[rt]
        else:
            raise RuntimeError(f"unsupported opcode 0x{op:02x} at pc=0x{pc:x}")
        self.pc = npc
        self.steps += 1

    def run(self, max_steps=9000):
        try:
            while not self.halted and self.steps < max_steps:
                self.step()
        except RuntimeError as e:
            self.error = str(e)
        return self
