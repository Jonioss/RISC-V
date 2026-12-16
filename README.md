# RISC-V Single-Cycle Processor (VHDL)

A single-cycle processor for a subset of the **RV32I** instruction set, written in VHDL-2008 and built module by module following the single-cycle datapath of Patterson & Hennessy, *Computer Organization and Design – RISC-V Edition*, Chapter 4.

The design runs real RISC-V machine code: a program is assembled into a `program.hex` file, loaded into instruction memory at the start of simulation, and executed one instruction per clock cycle.

**Status:** the single-cycle core works and passes the test program in simulation (Questa/ModelSim). Next steps are listed in the [Roadmap](#roadmap).

---

## Contents

- [Supported instructions](#supported-instructions)
- [Architecture](#architecture)
- [Modules](#modules)
- [Control signals](#control-signals)
- [Getting started](#getting-started)
- [Test program](#test-program)
- [Writing your own programs](#writing-your-own-programs)
- [Repository structure](#repository-structure)
- [Known limitations](#known-limitations)
- [Roadmap](#roadmap)
- [References](#references)

---

## Supported instructions

16 instructions covering every RV32I instruction format (R, I, S, B, U, J):

| Format | Instructions | Operation |
|---|---|---|
| R | `add`, `sub`, `and`, `or`, `slt` | `rd = rs1 op rs2` |
| I | `addi`, `andi`, `ori`, `slti` | `rd = rs1 op imm` |
| I | `lw` | `rd = Mem[rs1 + imm]` |
| I | `jalr` | `rd = PC + 4; PC = (rs1 + imm) & ~1` |
| S | `sw` | `Mem[rs1 + imm] = rs2` |
| B | `beq`, `bne` | `if (rs1 == / != rs2) PC = PC + imm` |
| U | `lui` | `rd = imm << 12` |
| J | `jal` | `rd = PC + 4; PC = PC + imm` |

Any other opcode is executed as a no-op (no register or memory write, PC + 4).

---

## Architecture

Every instruction completes in one clock cycle. State is updated on the rising edge of `clk`: the PC, the register file and the data memory. Everything else is combinational.

```mermaid
flowchart LR
    PC[PC<br/>dff] --> IMEM[Instruction<br/>memory]
    IMEM -->|opcode| CTRL[Control<br/>unit]
    IMEM -->|rs1, rs2, rd| RF[Register<br/>file]
    IMEM --> IMM[Immediate<br/>generator]
    IMEM -->|funct3, funct7| ALUC[ALU<br/>control]
    CTRL -->|ALUOp| ALUC
    RF -->|rd1| ALU
    RF -->|rd2| MUXB((ALUSrc))
    IMM --> MUXB
    MUXB --> ALU
    ALUC -->|alu_ctrl| ALU
    ALU -->|address| DMEM[Data<br/>memory]
    RF -->|rd2| DMEM
    ALU --> WB((ResultSrc))
    DMEM --> WB
    IMM --> WB
    PC --> ADD4[PC + 4]
    PC --> ADDI[PC + imm]
    IMM --> ADDI
    ADD4 --> WB
    WB -->|write data| RF
    ADD4 --> NPC((next PC))
    ADDI --> NPC
    ALU -->|jalr target| NPC
    NPC --> PC
```

**Write-back** (`ResultSrc`) selects what is written to `rd`:

| ResultSrc | Value | Used by |
|---|---|---|
| `00` | ALU result | R-type, I-type |
| `01` | data memory | `lw` |
| `10` | PC + 4 | `jal`, `jalr` |
| `11` | immediate | `lui` |

**Next PC:**

```
branch  = B and (zero xor instr[12])        -- instr[12] = funct3[0]: beq / bne
next_pc = (alu_res with bit 0 cleared)  if J_reg = 1     -- jalr
          PC + imm                      if J = 1 or branch = 1   -- jal, taken branch
          PC + 4                        otherwise
```

Branches compare with a subtraction: `zero = 1` means `rs1 = rs2`. `beq` (funct3 = `000`) is taken when `zero = 1`, `bne` (funct3 = `001`) when `zero = 0`.

---

## Modules

All sources are in `src/`.

| File | Entity | Description |
|---|---|---|
| `top.vhd` | `top` | Connects all modules; next-PC and write-back multiplexers. Generic `FILENAME` selects the program file. |
| `dff.vhd` | `dff` | Program counter: an `n`-bit register (default 32) with synchronous reset. Note: input port is `q`, output port is `d`. |
| `adder.vhd` | `adder` | PC adder: `pc + 4` when `ctrl_add = '1'`, `pc + imm` when `ctrl_add = '0'`. Two instances: `PCU_ADD4`, `PCU_IMM`. |
| `imem.vhd` | `imem` | Instruction memory, 256 words (1 KiB), asynchronous read. Loaded from a hex file at elaboration with an `impure function` (`hread`, VHDL-2008). Unused words are filled with `0x00000013` (`nop`). |
| `reg_file.vhd` | `reg_file` | 32 × 32-bit registers, two asynchronous read ports, one synchronous write port. Writes to `x0` are ignored, so `x0` is always 0. |
| `imm_gen.vhd` | `imm_gen` | Builds the 32-bit sign-extended immediate for I, S, B, U and J formats, based on the opcode. |
| `control_unit.vhd` | `control_unit` | Main control: decodes the 7-bit opcode into the datapath control signals. |
| `alu_control.vhd` | `alu_control` | Second-level ALU decoder: `ALUOp` + `funct3` + `instr[30]` + `instr[5]` → 4-bit ALU operation. |
| `alu.vhd` | `alu` | 32-bit ALU: AND, OR, ADD, SUB, SLT. Outputs `res`, `zero`, `ovf` (carry out). |
| `data_mem.vhd` | `data_mem` | Data memory, 256 words (1 KiB), synchronous write, asynchronous read (output is 0 when `MemRead = '0'`). |

Both memories are word-addressed using address bits `[9:2]`: byte addresses are divided by 4, and only word-aligned accesses are supported.

### ALU encoding

The ALU uses the Patterson & Hennessy encoding, where the 4 bits map to the ALU's internal structure (bit 2 = invert B and carry in 1, bits 1:0 = output select):

| alu_ctrl | Operation | Used by |
|---|---|---|
| `0000` | AND | `and`, `andi` |
| `0001` | OR | `or`, `ori` |
| `0010` | ADD | `add`, `addi`, `lw`, `sw`, `jalr` |
| `0110` | SUB | `sub`, `beq`, `bne` |
| `0111` | SLT | `slt`, `slti` |

`ALUOp` from the main control: `00` = add (loads, stores, jalr), `01` = subtract (branches), `10` = decode from `funct3`/`funct7`. For `funct3 = 000`, `sub` is selected only when `instr[5] = 1` (R-type) **and** `instr[30] = 1`, so `addi` with a negative immediate is not decoded as `sub`.

---

## Control signals

Generated by `control_unit.vhd` from the opcode (`instr[6:0]`):

| Instruction | Opcode | RegWrite | ALUSrc | MemRead | MemWrite | ResultSrc | ALUOp | B | J | J_reg |
|---|---|---|---|---|---|---|---|---|---|---|
| R-type | `0110011` | 1 | 0 | 0 | 0 | `00` | `10` | 0 | 0 | 0 |
| I-type ALU | `0010011` | 1 | 1 | 0 | 0 | `00` | `10` | 0 | 0 | 0 |
| `lw` | `0000011` | 1 | 1 | 1 | 0 | `01` | `00` | 0 | 0 | 0 |
| `sw` | `0100011` | 0 | 1 | 0 | 1 | `00` | `00` | 0 | 0 | 0 |
| `beq`, `bne` | `1100011` | 0 | 0 | 0 | 0 | `00` | `01` | 1 | 0 | 0 |
| `jal` | `1101111` | 1 | 0 | 0 | 0 | `10` | `00` | 0 | 1 | 0 |
| `jalr` | `1100111` | 1 | 1 | 0 | 0 | `10` | `00` | 0 | 1 | 1 |
| `lui` | `0110111` | 1 | 0 | 0 | 0 | `11` | `00` | 0 | 0 | 0 |

---

## Getting started

### Requirements

One of:

- **Questa / ModelSim** with VHDL-2008 support (the `Makefile` uses `vlib`, `vcom -2008`, `vsim`)
- **GHDL** (open source)
- **Vivado** (simulation and synthesis)

VHDL-2008 is required because `imem.vhd` uses `hread` on a `std_logic_vector`.

### Questa / ModelSim

Set up the tool paths (see `run_settings.sh` for an example), then from the repository root:

```bash
make top      # compile all sources and open top in the GUI
make dff      # compile and open only the PC register
make clean    # remove work/, transcript, vsim.wlf
```

In the simulator, drive `clk` with a clock, hold `rst = '1'` for the first cycle, then release it and run. Watch `pc_out`, `instr_out` and `alu_out`. `program.hex` must be in the directory the simulator runs from.

### GHDL

```bash
ghdl -a --std=08 src/*.vhd
ghdl -e --std=08 top
```

`top` has ports, so for a full run add a small testbench that generates `clk` and `rst` and instantiates `top`.

### Vivado

Add all files in `src/` as design sources and set their file type to **VHDL 2008**. Add `program.hex` to the project (or set the `FILENAME` generic of `top` to its absolute path), since Vivado looks for it relative to the simulation/synthesis run directory. Set `top` as the top module.

---

## Test program

`program.hex` contains a 12-instruction program that uses every instruction format:

| Address | Word | Instruction | Effect |
|---|---|---|---|
| `0x00` | `00500093` | `addi x1, x0, 5` | x1 = 5 |
| `0x04` | `00300113` | `addi x2, x0, 3` | x2 = 3 |
| `0x08` | `002081B3` | `add x3, x1, x2` | x3 = 8 |
| `0x0C` | `40208233` | `sub x4, x1, x2` | x4 = 2 |
| `0x10` | `00302423` | `sw x3, 8(x0)` | Mem[8] = 8 |
| `0x14` | `00802283` | `lw x5, 8(x0)` | x5 = 8 |
| `0x18` | `00130313` | `Loop: addi x6, x6, 1` | x6 = x6 + 1 |
| `0x1C` | `FE131EE3` | `bne x6, x1, Loop` | repeats until x6 = 5 |
| `0x20` | `123453B7` | `lui x7, 0x12345` | x7 = 0x12345000 |
| `0x24` | `0080046F` | `jal x8, 8` | x8 = 0x28, jump to 0x2C |
| `0x28` | `06300493` | `addi x9, x0, 99` | skipped by the jump (x9 stays 0) |
| `0x2C` | `0000006F` | `jal x0, 0` | jumps to itself: end of program |

### Expected trace

| Cycle(s) | PC | alu_out | Notes |
|---|---|---|---|
| 1–6 | `00` → `14` | 5, 3, 8, 2, 8, 8 | setup, store, load |
| 7–16 | `18` ↔ `1C` | loop | 5 iterations; `bne` falls through when `alu_out = 0` (x6 − x1 = 0) |
| 17 | `20` | – | `lui` (ALU not used) |
| 18 | `24` | – | `jal`: next PC is `2C`, not `28` |
| 19 → | `2C` | – | stays at `2C` forever |

If the PC never leaves the `18`/`1C` loop, check the branch logic; if it goes to `28` after `24`, check `jal`.

---

## Writing your own programs

1. Write RV32I assembly using only the [supported instructions](#supported-instructions).
2. Assemble it, for example with [Ripes](https://github.com/mortbopet/Ripes) (choose a single-cycle RV32I processor, write the program in the editor, and copy the hex words from the executable-code view), or with the RISC-V GNU toolchain (`riscv64-unknown-elf-as -march=rv32i -mabi=ilp32`, then `riscv64-unknown-elf-objcopy -O binary` and a short script that prints each 4-byte little-endian word as 8 hex digits).
3. Save the result as `program.hex`: **one 32-bit word per line, in hex, no `0x` prefix**, first line = address `0x00`.
4. Ripes also runs the program, so you can compare its register values with your simulation.

The memory holds at most 256 instructions. End the program with `jal x0, 0` (an infinite loop) so the PC does not run into the `nop` padding.

---

## Repository structure

```
.
├── src/              VHDL sources (one entity per file)
├── program.hex       Test program loaded into instruction memory
├── ALU_spec.pdf      Specification for the full RV32I ALU (next step)
├── Makefile          Questa/ModelSim targets: top, dff, clean
└── run_settings.sh   Example environment setup for Questa and Vivado
```

---

## Known limitations

- **`slt`/`slti` compare unsigned.** The ALU uses `unsigned(a) < unsigned(b)`, so it behaves like `sltu`. Negative operands give the wrong result (e.g. `slt` of −1 and 1 returns 0).
- **Word accesses only.** No `lb`, `lh`, `lbu`, `lhu`, `sb`, `sh`; addresses must be multiples of 4.
- **Not implemented:** `auipc`, `xor`/`xori`, shifts, `sltu`/`sltiu`, `blt`/`bge`/`bltu`/`bgeu`, `fence`, `ecall`, `ebreak`, CSRs. Unknown opcodes behave as `nop`.
- **Small memories:** 1 KiB instruction memory, 1 KiB data memory; address bits above bit 9 are ignored (addresses wrap).
- **Memories use asynchronous read**, which maps to LUT RAM on an FPGA, not block RAM.
- **No overflow handling**, as in the RISC-V specification; the ALU's `ovf` output is the carry out and is exported only for observation.

---

## Roadmap

- [ ] **Full RV32I ALU**: XOR, shifts (barrel shifter), SLTU, signed SLT, following `ALU_spec.pdf` (encoding `alu_ctrl = funct7[5] & funct3`, with SLTU = `1010`).
- [ ] **All branches**: `blt`, `bge`, `bltu`, `bgeu`, with `branch = B and (zero xor funct3[0] xor funct3[2])`.
- [ ] **Self-checking testbenches** for each module and for the full CPU.
- [ ] **Byte and halfword loads/stores** and `auipc`, completing RV32I.
- [ ] **5-stage pipeline** (IF, ID, EX, MEM, WB) with forwarding and hazard detection.
- [ ] **FPGA**: run on the Digilent Arty Z7-20 (Zynq-7020) with memory-mapped LEDs and buttons.

---

## References

- D. A. Patterson, J. L. Hennessy, *Computer Organization and Design RISC-V Edition: The Hardware/Software Interface*, Morgan Kaufmann. Chapter 2 (instruction set) and Chapter 4 (§4.1–4.4, the single-cycle processor).
- *The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA*, RISC-V International ([docs.riscv.org](https://docs.riscv.org)). Chapter 2 (RV32I) and the instruction set listings.
- [Ripes](https://github.com/mortbopet/Ripes): graphical RISC-V simulator and assembler.
