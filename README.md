# RISC-V Single-Cycle Processor (VHDL)

A single-cycle processor for a subset of the **RV32I** instruction set, written in VHDL-2008 and built module by module following the single-cycle datapath of Patterson & Hennessy, *Computer Organization and Design – RISC-V Edition*, Chapter 4.

The design runs real RISC-V machine code: a program is assembled into a hex file, loaded into instruction memory at the start of simulation, and executed one instruction per clock cycle.

**Status:** the single-cycle core runs both test programs correctly in simulation (Questa/ModelSim). The ALU supports every RV32I computational operation (add, sub, shifts, signed and unsigned compare, xor, or, and). Next steps are listed in the [Roadmap](#roadmap).

---

## Contents

- [Supported instructions](#supported-instructions)
- [Architecture](#architecture)
- [Modules](#modules)
- [ALU](#alu)
- [Control signals](#control-signals)
- [Getting started](#getting-started)
- [Test programs](#test-programs)
- [Writing your own programs](#writing-your-own-programs)
- [Repository structure](#repository-structure)
- [Known limitations](#known-limitations)
- [Roadmap](#roadmap)
- [References](#references)

---

## Supported instructions

26 instructions covering every RV32I instruction format (R, I, S, B, U, J):

| Format | Instructions | Operation |
|---|---|---|
| R | `add`, `sub`, `and`, `or`, `xor` | `rd = rs1 op rs2` |
| R | `sll`, `srl`, `sra` | `rd = rs1 shifted by rs2[4:0]` |
| R | `slt`, `sltu` | `rd = (rs1 < rs2) ? 1 : 0`, signed / unsigned |
| I | `addi`, `andi`, `ori`, `xori` | `rd = rs1 op imm` |
| I | `slli`, `srli`, `srai` | `rd = rs1 shifted by shamt` |
| I | `slti`, `sltiu` | `rd = (rs1 < imm) ? 1 : 0`, signed / unsigned |
| I | `lw`, `lb`, `lh`, `lbu`, `lhu` | `rd = Mem[rs1 + imm]` |
| I | `jalr` | `rd = PC + 4; PC = (rs1 + imm) & ~1` |
| S | `sw`, `sb`, `sh` | `Mem[rs1 + imm] = rs2` |
| B | `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu` | `if (rs1 == / != rs2) PC = PC + imm` |
| U | `lui` | `rd = imm << 12` |
| U | `auipc`| `rd = PC + (imm << 12)` |
| J | `jal` | `rd = PC + 4; PC = PC + imm` |

Any other opcode is executed as a no-op (no register or memory write, PC + 4).

---

## Architecture

Every instruction completes in one clock cycle. State is updated on the rising edge of `clk`: the PC, the register file and the data memory. Everything else is combinational.

```mermaid
flowchart LR
    rst([rst]) --> PC[PC]
    clk([clk]) --> PC
    clk --> RF
    clk --> DMEM

    PC -->|pc| IMEM[IMEM]
    PC --> ADD4(("+ 4"))
    PC --> ADDIMM(("+ imm"))
    PC -->|1| MUXA[/"ALUSrcA mux"\]
    PC --> pc_out([pc])

    IMEM -->|instr| instr_out([instr])
    IMEM -->|"instr[6:0]"| CTRL[Control Unit]
    IMEM -->|"addr_rd1, addr_rd2, addr_wr"| RF[Register File]
    IMEM --> IMMGEN[Immediate Generator]
    IMEM -->|"[14:12], [30], [5]"| ALUCTRL[ALU Control]
    IMEM -->|"[14]"| XOR1{{XOR}}
    IMEM -->|"[12]"| XOR2{{XOR}}

    CTRL -->|RegWrite| RF
    CTRL -->|ALUSrcA| MUXA
    CTRL -->|ALUSrc| MUXB[/"ALUSrc mux"\]
    CTRL -->|ALUOp| ALUCTRL
    CTRL -->|MemWrite, MemRead| DMEM[Data Memory]
    CTRL -->|ResultSrc| WB[/"wb_data mux"\]
    CTRL -->|B| AND{{AND}}
    CTRL -->|J| OR{{OR}}
    CTRL -->|J_reg| MUXJ[/"next PC mux 2"\]

    IMMGEN -->|"imm (1)"| MUXB
    IMMGEN -->|imm| ADDIMM
    IMMGEN -->|"imm (11)"| WB

    RF -->|"rd1 (0)"| MUXA
    RF -->|"rd2 (0)"| MUXB
    RF -->|"rd2 → data_wr"| DMEM

    MUXA -->|A| ALU[ALU]
    MUXB -->|B| ALU
    ALUCTRL -->|alu_ctrl| ALU

    ALU -->|"res → addr"| DMEM
    ALU -->|"res (00)"| WB
    ALU -->|"res (1)"| MUXJ
    ALU -->|zero| XOR1
    ALU --> alu_out([alu_out])
    ALU --> ovf([ovf])

    XOR1 --> XOR2
    XOR2 --> AND
    AND -->|branch| OR
    OR --> MUXPC[/"next PC mux 1"\]
    ADD4 -->|0| MUXPC
    ADDIMM -->|1| MUXPC
    MUXPC -->|0| MUXJ
    MUXJ --> PC

    DMEM -->|"data_rd (01)"| WB
    ADD4 -->|"pc + 4 (10)"| WB
    WB -->|"wb_data → wr_data"| RF
```

**Write-back** (`ResultSrc`) selects what is written to `rd`:

| ResultSrc | Value | Used by |
|---|---|---|
| `00` | ALU result | R-type, I-type, `auipc` (ALU computes PC + imm) |
| `01` | data memory | `lb`, `lh`, `lw`, `lbu`, `lhu` |
| `10` | PC + 4 | `jal`, `jalr` |
| `11` | immediate | `lui` |

**Next PC:**

```
branch  = B and (zero xor instr[12] xor instr[14])   -- funct3[0], funct3[2]
next_pc = (alu_res with bit 0 cleared)  if J_reg = 1     -- jalr
          PC + imm                      if J = 1 or branch = 1   -- jal, taken branch
          PC + 4                        otherwise
```

`beq`/`bne` compare with a subtraction (`zero = 1` means `rs1 = rs2`), `blt`/`bge` with SLT and `bltu`/`bgeu` with SLTU (`zero = 1` means "not less than"). `funct3[0]` inverts the condition (`beq`↔`bne`, `blt`↔`bge`, `bltu`↔`bgeu`), and `funct3[2]` compensates for the different meaning of `zero` after SLT/SLTU.

---

## Modules

Design sources are in `src/design/`, testbenches in `src/testbenches/`.

| File | Entity | Description |
|---|---|---|
| `top.vhd` | `top` | Connects all modules; next-PC and write-back multiplexers. Generic `FILENAME` selects the program file. |
| `dff.vhd` | `dff` | Program counter: an `n`-bit register (default 32) with synchronous reset. Note: input port is `q`, output port is `d`. |
| `adder.vhd` | `adder` | PC adder: `pc + 4` when `ctrl_add = '1'`, `pc + imm` when `ctrl_add = '0'`. Two instances: `PCU_ADD4`, `PCU_IMM`. |
| `imem.vhd` | `imem` | Instruction memory, 256 words (1 KiB), asynchronous read. Loaded from a hex file at elaboration with an `impure function` (`hread`, VHDL-2008). Unused words are filled with `0x00000013` (`nop`). |
| `reg_file.vhd` | `reg_file` | 32 × 32-bit registers, two asynchronous read ports, one synchronous write port. Writes to `x0` are ignored, so `x0` is always 0. |
| `imm_gen.vhd` | `imm_gen` | Builds the 32-bit sign-extended immediate for I, S, B, U and J formats, based on the opcode. |
| `control_unit.vhd` | `control_unit` | Main control: decodes the 7-bit opcode into the datapath control signals. |
| `alu_control.vhd` | `alu_control` | Second-level ALU decoder: `ALUOp` + `funct3` + `instr[30]` + `instr[5]` → 4-bit ALU operation (see [ALU](#alu)). |
| `alu.vhd` | `alu` | 32-bit ALU: add/sub, shifts, slt/sltu, xor, or, and. Outputs `res`, `zero`, `ovf` (carry out). |
| `barrelshifter.vhd` | `barrelshifter` | 5-stage logarithmic shifter used by the ALU for SLL, SRL and SRA. |
| `data_mem.vhd` | `data_mem` | Data memory, 256 words (1 KiB), synchronous write, asynchronous read (output is 0 when `MemRead = '0'`). |

Both memories are word-addressed using address bits `[9:2]`: byte addresses are divided by 4, and only word-aligned accesses are supported.

---

## ALU

The full specification, with the instruction encodings it is derived from and test vectors, is in [`ALU_spec.pdf`](docs/specs/ALU_spec.pdf).

### Encoding

| alu_ctrl | Operation | Result | Used by |
|---|---|---|---|
| `0000` | ADD | `a + b` | `add`, `addi`, `lw`, `sw`, `jalr` |
| `1000` | SUB | `a - b` | `sub`, `beq`, `bne` |
| `0001` | SLL | `a << b[4:0]` | `sll`, `slli` |
| `0010` | SLT | `signed(a) < signed(b)` | `slt`, `slti` |
| `1010` | SLTU | `unsigned(a) < unsigned(b)` | `sltu`, `sltiu` |
| `0100` | XOR | `a xor b` | `xor`, `xori` |
| `0101` | SRL | `a >> b[4:0]`, zeros in | `srl`, `srli` |
| `1101` | SRA | `a >> b[4:0]`, sign bit in | `sra`, `srai` |
| `0110` | OR | `a or b` | `or`, `ori` |
| `0111` | AND | `a and b` | `and`, `andi` |

Bits `alu_ctrl[2:0]` select the result (they drive the ALU's output multiplexer), and bit `alu_ctrl[3]` modifies it: subtract instead of add, arithmetic instead of logical right shift, unsigned instead of signed compare. For every operation except SLTU the code equals `funct7[5] & funct3`. SLTU uses `1010` instead of `0011` so that SLT and SLTU share one comparator.

### Structure

| Block | Implementation |
|---|---|
| Add / subtract | `b` or `not b` (selected by `alu_ctrl[3]`), one adder with carry-in = `alu_ctrl[3]` |
| Shifter | `barrelshifter`: 5 stages shifting by 16, 8, 4, 2, 1, controlled by `b[4:0]`. Left shifts reverse the bit order before and after the stages. `c(1)` = arithmetic, `c(0)` = right |
| Compare | 33-bit signed comparison; the extra bit is the sign bit for SLT and `0` for SLTU |
| Logic | `a xor b`, `a or b`, `a and b` |
| Output mux | selected by `alu_ctrl[2:0]`; the unused code `011` gives 0 |

### ALU control

`ALUOp` comes from the main control: `00` = add (loads, stores, `jalr`), `01` = branch compare, `10` = decode from `funct3`/`funct7`.

- `ALUOp = 01`: `funct3` `00x` → SUB, `10x` → SLT, `11x` → SLTU (the ALU side of `blt`/`bge`/`bltu`/`bgeu` is ready; the branch logic in `top.vhd` currently handles only `beq`/`bne`).
- `ALUOp = 10`: the operation follows `funct3`. `instr[30]` selects SUB only for R-type instructions (`instr[5] = 1`), so `addi` with a negative immediate is not decoded as `sub`, and selects SRA vs SRL for both `sra` and `srai`.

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

The new ALU instructions need no changes here: they use the R-type and I-type opcodes, and the ALU control does the rest.

---

## Getting started

### Requirements

- **Questa / ModelSim** with VHDL-2008 support (the `Makefile` uses `vlib`, `vcom -2008`, `vsim`)
- **Vivado** (simulation and synthesis)

VHDL-2008 is required: `imem.vhd` uses `hread` on a `std_logic_vector`, and the testbenches use `to_hstring` and `std.env.stop`.

### Questa / ModelSim

Set up the tool paths, then from the repository root:

```bash
make top            # compile all design sources and complete a run of tb_riscv testbench
make barrelshifter  # compile and run the barrel shifter testbench
make pc             # compile and run the program counter testbench
make alu            # compile and run the ALU testbench
make data_mem       # compile and run the data memory testbench
make imem           # compile and run the instruction memory testbench
make reg_file       # compile and run the register file testbench
make clean          # remove work/, transcript, vsim.wlf
```

`barrelshifter.vhd` must be compiled before `alu.vhd`, because the ALU instantiates it.

In the simulator, drive `clk` with a clock, hold `rst = '1'` for the first cycle, then release it and run. Watch `pc_out`, `instr_out` and `alu_out`; set their radix to hexadecimal. To see the registers, add `/top/REGU/reg_arr` to the wave window.

The program file is chosen with the `FILENAME` generic of `top` (the default is set in `top.vhd`, relative to the directory the simulator runs from). To choose a program without editing the VHDL:

```bash
vsim -gFILENAME=programs/alu_test.hex -voptargs=+acc work.top
```

### Testbenches

Self-checking testbench for top module, manual testbenches for the rest.

| Testbench | Checks |
|---|---|
| `tb_barrelshifter.vhd` | every mode (SLL, SRL, SRA) |
| `tb_pc.vhd` | count up and branch |
| `tb_alu.vhd` | all operations |
| `tb_data_mem.vhd` | read and write to memory |
| `tb_imem.vhd` | use incrementing pc to traverse all 256 instruction memory cells |
| `tb_reg_file.vhd` | writes/reads to/from different registers |
| `tb_riscv.vhd` | complete run of RISC-V with check of register value mismatch at the end |
| `tb_riscv_v1_3.vhd` | a testbench to test instructions implemented in V1.3 (Byte / Halfword load/store, branches and auipc) |

### Vivado

Tested with Vivado 2025.2 (simulator: XSim).

**1. Create the project**

1. *Create Project* → *RTL Project*. Part: `xc7z020clg400-1` (Zynq-7020, as on the Digilent Arty Z7-20), or choose the board directly if the Digilent board files are installed.
2. *Add Sources* → *Add or create design sources* → add every file in `src/design/`.
3. Select all sources → *Source File Properties* → set *Type* to **VHDL 2008**. Without this, `imem.vhd` does not compile.
4. Right-click `top` → *Set as Top*.

**2. Point the processor to a program**

The simulator does not run from the repository root, so a relative path such as `programs/alu_test.hex` is not found. Either:

- *Settings* → *Simulation* → *Elaboration* → *Generics/Parameters*: add `FILENAME` with the **absolute** path, e.g. `/home/<user>/RISC-V/programs/alu_test.hex`, or
- add the `.hex` file as a simulation source (*Add Sources* → *Add or create simulation sources*). Vivado copies it into the simulation directory (`<project>.sim/sim_1/behav/xsim`), where the plain file name `alu_test.hex` works.

Setting the path in Vivado keeps machine-specific paths out of the VHDL. If elaboration stops with

```
ERROR: [VRFC 10-2551] failed to open VHDL file '...alu_test.hex' in mode 'r'
```

the path is wrong: check it character by character (`ls` the exact path in a terminal).

**3. Run the behavioral simulation**

*Run Simulation* → *Run Behavioral Simulation*, then in the Tcl console:

```tcl
add_force {/top/clk} {0 0ns} {1 5ns} -repeat_every 10ns
add_force {/top/rst} {1 0ns} {0 40ns}
restart
run 400ns
```

This gives a 100 MHz clock and holds reset for the first rising edges, so the PC starts at 0. Without a reset the PC stays `U`/`X` forever. To see internal signals (`pc`, `next_pc`, `alu_res`, the control signals), select `top` in the *Scope* window and drag signals from *Objects* into the wave window; set the radix of the buses to hexadecimal.

`programs/alu_test.hex` in XSim: the PC goes `00 → 44`, `4C → 58 → 5C → 60 → 50`, and stays at `54` (`0x48` is skipped because `beq` is taken). `alu_out` shows the expected value of every instruction (see [Test programs](#test-programs)); `branch` is 1 only at `0x44`, `J` at the two `jal`s, `J_reg` at `jalr`.

![Behavioral simulation of alu_test.hex in Vivado XSim](docs/images/vivado_sim_alu_test.png)

**4. RTL schematic**

*RTL Analysis* → *Open Elaborated Design* → *Schematic* shows the design as Vivado elaborates `top.vhd`: every instance (`PCU`, `PCU_ADD4`, `PCU_IMM`, `IMEMU`, `REGU`, `IMMU`, `CTRLU`, `ALUCTRLU`, `ALUU`, `DMEMU`) and the logic written directly in `top.vhd`:

| Schematic cell | VHDL in `top.vhd` |
|---|---|
| `alu_b_i` (RTL_MUX) | `alu_b <= rd2 when ALUSrc = '0' else imm` |
| `wb_data_i` (RTL_MUX, 4 inputs) | the `ResultSrc` write-back mux |
| `branch0_i` (RTL_XOR) + `branch_i` (RTL_AND) | `branch <= B and (zero xor instr(12))` |
| `next_pc1_i` (RTL_OR) | `J = '1' or branch = '1'` |
| `next_pc_i`, `next_pc_i__0` (RTL_MUX) | the two levels of the `next_pc` conditional assignment |

![RTL schematic of top in Vivado](docs/images/vivado_rtl_schematic.png)

**5. Synthesis and implementation**

Results for `top` with `programs/alu_test.hex` on the Zynq-7020 (`xc7z020clg400-1`), with a 15 ns clock constraint (66.7 MHz):

| | Result |
|---|---|
| Setup (WNS) | +2.534 ns, 0 failing endpoints |
| Hold (WHS) | +0.334 ns, 0 failing endpoints |
| Estimated maximum clock | ≈ 80 MHz (1 / (15 ns − 2.534 ns)) |
| LUT / LUTRAM / FF | 472 / 44 / 32 (under 1 % of the device) |
| I/O | 99 of 125 (79 %) |
| Total on-chip power | 0.148 W (0.105 W static, 0.043 W dynamic) |

![Timing summary](docs/images/vivado_timing_summary.png)

**Critical path.** All ten worst paths start and end at the program counter (`PCU/d_reg[9]` → `PCU/d_reg[31]`): this is the single-cycle loop itself. The PC addresses the instruction memory, the instruction addresses the register file (`RAMD32`, LUT RAM), `rd1` goes through the ALU, and the result comes back as the next PC. The path has 12 logic levels; of its 12.4 ns, only 2.4 ns is logic and 10.0 ns is routing. Pipelining would cut this loop into five shorter stages.

![Ten worst setup paths](docs/images/vivado_timing_paths.png)

![Critical path: register file → ALU logic → PC](docs/images/vivado_critical_path.png)

**Reading the utilization.**

- **32 flip-flops:** only the PC. The register file (32 × 32 bits, written on the clock edge, read asynchronously) is mapped to LUT RAM (`RAMD32`), not flip-flops.
- **No data memory.** The instruction memory is a ROM whose contents are fixed at synthesis, and `alu_test.hex` contains no `lw` or `sw`. Vivado sees that `MemWrite` and `MemRead` can never be 1 and removes the data memory. A program with loads and stores gives a larger design; numbers for one program describe that program, not the processor in general.
- **99 I/O:** the debug outputs `pc_out`, `instr_out`, `alu_out` (3 × 32) plus `ovf`, `clk`, `rst`. They are useful in simulation but take 79 % of the package pins and most of the dynamic power (I/O: 0.034 W of 0.043 W). For the board, `top` will be wrapped in a smaller top level that drives LEDs.

![Utilization](docs/images/vivado_utilization.png)

![Power](docs/images/vivado_power.png)

![Placed design on the device](docs/images/vivado_device.png)

---

## Test programs

### 1. `programs/program.hex`: every instruction format

A 12-instruction program that uses R, I, S, B, U and J instructions:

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

Expected PC trace: `00 → 14`, then `18 ↔ 1C` five times, then `20 → 24 → 2C`, where it stays. If the PC never leaves the `18`/`1C` loop, check the branch logic; if it goes to `28` after `24`, check `jal`.

### 2. `programs/alu_test.hex`: ALU, `beq`, `jalr`

25 instructions that exercise every new ALU operation with values that tell the variants apart (signed vs unsigned, logical vs arithmetic shift), plus `beq`, `andi`, `ori` and a function call with `jal`/`jalr`.

| Address | Word | Instruction | Expected result |
|---|---|---|---|
| `0x00` | `FF800093` | `addi x1, x0, -8` | x1 = `FFFFFFF8` (−8) |
| `0x04` | `00300113` | `addi x2, x0, 3` | x2 = `00000003` |
| `0x08` | `800001B7` | `lui x3, 0x80000` | x3 = `80000000` |
| `0x0C` | `00211233` | `sll x4, x2, x2` | x4 = `00000018` (3 << 3) |
| `0x10` | `01F11293` | `slli x5, x2, 31` | x5 = `80000000` |
| `0x14` | `0020D333` | `srl x6, x1, x2` | x6 = `1FFFFFFF` (zeros in) |
| `0x18` | `4020D3B3` | `sra x7, x1, x2` | x7 = `FFFFFFFF` (−8 >> 3 = −1) |
| `0x1C` | `01F1D413` | `srli x8, x3, 31` | x8 = `00000001` |
| `0x20` | `4041D493` | `srai x9, x3, 4` | x9 = `F8000000` (sign in) |
| `0x24` | `0020A533` | `slt x10, x1, x2` | x10 = `00000001` (−8 < 3) |
| `0x28` | `0020B5B3` | `sltu x11, x1, x2` | x11 = `00000000` (`FFFFFFF8` > 3) |
| `0x2C` | `FFF0A613` | `slti x12, x1, -1` | x12 = `00000001` (−8 < −1) |
| `0x30` | `FFF13693` | `sltiu x13, x2, -1` | x13 = `00000001` (3 < `FFFFFFFF`) |
| `0x34` | `0020C733` | `xor x14, x1, x2` | x14 = `FFFFFFFB` |
| `0x38` | `FFF0C793` | `xori x15, x1, -1` | x15 = `00000007` (not x1) |
| `0x3C` | `C0000813` | `addi x16, x0, -1024` | x16 = `FFFFFC00` (imm bit 30 = 1, must stay ADD) |
| `0x40` | `401108B3` | `sub x17, x2, x1` | x17 = `0000000B` (3 − (−8)) |
| `0x44` | `00D50463` | `beq x10, x13, +8` | taken: skips `0x48` |
| `0x48` | `06300913` | `addi x18, x0, 99` | skipped: x18 stays `00000000` |
| `0x4C` | `00C009EF` | `jal x19, +12` | x19 = `00000050`, jump to `0x58` |
| `0x50` | `00700A13` | `addi x20, x0, 7` | x20 = `00000007` (after the return) |
| `0x54` | `0000006F` | `jal x0, 0` | end: stays here |
| `0x58` | `0F00FA93` | `andi x21, x1, 0x0F0` | x21 = `000000F0` |
| `0x5C` | `10016B13` | `ori x22, x2, 0x100` | x22 = `00000103` |
| `0x60` | `00098067` | `jalr x0, 0(x19)` | return to `0x50` |

Expected PC trace: `00 → 44` in steps of 4, then `4C → 58 → 5C → 60 → 50 → 54`, where it stays. `0x48` never appears (`beq` taken).

### 3. `programs/imem_test.hex`: Instruction Memory

256 instructions, used in `tb_imem.vhd` to test out the instruction memory's correctness in a testbench.

### 4. `programs/v1_3_test.hex`: V1.3 test - Byte / Halfword Load / Store, Conditional Branch, AUIPC

Self-checking. Instructions to test out correct implementation of new instructions in v1.3.

| Address | Word | Instruction | Expected result |
|---|---|---|---|
| `0x00` | `00000097` | `auipc x1, 0x0` | x1 = `00000000` (PC) |
| `0x04` | `00001117` | `auipc x2, 0x1` | x2 = `00001004` (PC + 0x1000) |
| `0x08` | `FFE00193` | `addi x3, x0, -2` | x3 = `FFFFFFFE` (−2) |
| `0x0C` | `00300023` | `sb x3, 0(x0)` | byte 0 = `FE` (only the low byte) |
| `0x10` | `00301123` | `sh x3, 2(x0)` | bytes 2–3 = `FFFE`, word 0 = `FFFE00FE` |
| `0x14` | `00000203` | `lb x4, 0(x0)` | x4 = `FFFFFFFE` (sign extended) |
| `0x18` | `00004283` | `lbu x5, 0(x0)` | x5 = `000000FE` (zero extended) |
| `0x1C` | `00201303` | `lh x6, 2(x0)` | x6 = `FFFFFFFE` (sign extended) |
| `0x20` | `00205383` | `lhu x7, 2(x0)` | x7 = `0000FFFE` (zero extended) |
| `0x24` | `00002403` | `lw x8, 0(x0)` | x8 = `FFFE00FE` (byte 1 untouched) |
| `0x28` | `00100493` | `addi x9, x0, 1` | x9 = `00000001` |
| `0x2C` | `0034E463` | `bltu x9, x3, +8` | taken (1 < `FFFFFFFE` unsigned): skips `0x30` |
| `0x30` | `06300513` | `addi x10, x0, 99` | skipped: x10 stays `00000000` |
| `0x34` | `0091E463` | `bltu x3, x9, +8` | not taken (`FFFFFFFE` > 1 unsigned) |
| `0x38` | `00100593` | `addi x11, x0, 1` | x11 = `00000001` (runs because `bltu` was not taken) |
| `0x3C` | `00000617` | `auipc x12, 0x0` | x12 = `0000003C` (PC) |
| `0x40` | `0000006F` | `jal x0, 0` | end: stays here |

---

## Writing your own programs

1. Write RV32I assembly using only the [supported instructions](#supported-instructions).
2. Assemble it, for example with [Ripes](https://github.com/mortbopet/Ripes) (choose a single-cycle RV32I processor, write the program in the editor, and copy the hex words from the executable-code view), or with the RISC-V GNU toolchain (`riscv64-unknown-elf-as -march=rv32i -mabi=ilp32`, then `riscv64-unknown-elf-objcopy -O binary` and a short script that prints each 4-byte little-endian word as 8 hex digits).
3. Save the result as a hex file: **one 32-bit word per line, in hex, no `0x` prefix**, first line = address `0x00`.
4. Ripes also runs the program, so you can compare its register values with your simulation.

The memory holds at most 256 instructions. End the program with `jal x0, 0` (an infinite loop) so the PC does not run into the `nop` padding.

---

## Repository structure

```
.
├── src/
│   ├── design/        VHDL sources (one entity per file)
│   └── testbenches/   testbenches
├── programs/          test programs (program.hex, alu_test.hex, imem_test.hex)
├── docs/images/       screenshots used in this README
├── docs/specs/ALU_spec.pdf       ALU specification: encoding, decode rules, structure, test vectors
└── Makefile           Questa/ModelSim targets: top, barrelshifter, clean
```

---

## Known limitations

- **Branches: `beq` and `bne` only.** The ALU and ALU control already support the compares for `blt`, `bge`, `bltu`, `bgeu`, but the branch condition in `top.vhd` uses only `funct3[0]`.
- **Not implemented:** `auipc`, `fence`, `ecall`, `ebreak`, CSRs. Unknown opcodes behave as `nop`.
- **Small memories:** 1 KiB instruction memory, 1 KiB data memory; address bits above bit 9 are ignored (addresses wrap).
- **Memories use asynchronous read**, which maps to LUT RAM on an FPGA, not block RAM.
- **No overflow handling**, as in the RISC-V specification; the ALU's `ovf` output is the carry out and is exported only for observation.

---

## Roadmap

- [x] **Full RV32I ALU**: XOR, shifts (barrel shifter), SLTU, signed SLT, following `docs/specs/ALU_spec.pdf`.
- [X] **All branches**: `blt`, `bge`, `bltu`, `bgeu`.
- [x] **Self-checking testbench for the full CPU** (compare register values after each test program).
- [x] **Byte and halfword loads/stores** and `auipc`, completing RV32I.
- [ ] **5-stage pipeline** (IF, ID, EX, MEM, WB) with forwarding and hazard detection.
- [ ] **FPGA**: run on the Digilent Arty Z7-20 (Zynq-7020) with memory-mapped LEDs and buttons.

---

## References

- D. A. Patterson, J. L. Hennessy, *Computer Organization and Design RISC-V Edition: The Hardware/Software Interface*, Morgan Kaufmann. Chapter 2 (instruction set) and Chapter 4 (§4.1–4.4, the single-cycle processor).
- *The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA*, RISC-V International ([docs.riscv.org](https://docs.riscv.org)). Chapter 2 (RV32I) and the instruction set listings.
- [Ripes](https://github.com/mortbopet/Ripes): graphical RISC-V simulator and assembler.
