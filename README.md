# MIPS 5-Stage Pipeline CPU in Verilog

A fully functional 5-stage MIPS pipeline CPU implemented in Verilog from scratch.
Features data forwarding, hazard detection, and supports R-type, I-type instructions
including ADD, SUB, AND, OR, ADDI, LW, SW, and BEQ — simulated using Icarus Verilog
and EPWave on EDA Playground.

---

## What is a Pipeline CPU?

A pipeline CPU processes multiple instructions simultaneously — like an assembly line.
While one instruction is executing, the next is being decoded, and the one after is
being fetched. This gives up to 5x speedup over a single-cycle CPU.

```
Cycle:        1    2    3    4    5    6    7
Instruction1: IF - ID - EX - MEM- WB
Instruction2:      IF - ID - EX - MEM- WB
Instruction3:           IF - ID - EX - MEM- WB
Instruction4:                IF - ID - EX - MEM- WB
Instruction5:                     IF - ID - EX - MEM- WB
```

---

## The 5 Stages

| Stage | Name | What it does |
|---|---|---|
| IF | Instruction Fetch | Fetch instruction from memory using PC |
| ID | Instruction Decode | Read registers, decode opcode, sign extend |
| EX | Execute | ALU performs operation, forwarding applied |
| MEM | Memory Access | Read/write data memory for LW/SW |
| WB | Write Back | Write result back to register file |

---

## Supported Instructions

| Instruction | Type | Operation |
|---|---|---|
| ADD | R-type | rd = rs + rt |
| SUB | R-type | rd = rs - rt |
| AND | R-type | rd = rs & rt |
| OR | R-type | rd = rs or rt |
| SLT | R-type | rd = (rs < rt) ? 1 : 0 |
| ADDI | I-type | rt = rs + immediate |
| LW | I-type | rt = Memory[rs + offset] |
| SW | I-type | Memory[rs + offset] = rt |
| BEQ | I-type | if rs==rt branch to target |

---

## Hazard Handling

### Data Forwarding
Forwards results directly from EX/MEM or MEM/WB pipeline registers
back to the EX stage — eliminates most stalls.

```
EX/MEM → EX  forwarding  (result 1 instruction ago)
MEM/WB → EX  forwarding  (result 2 instructions ago)
```

### Load-Use Hazard Detection
When a LW is immediately followed by an instruction that needs
its result, one stall cycle is inserted automatically.

```
LW  r1, 0(r0)    ← result available after MEM
ADD r2, r1, r3   ← needs r1 in EX → 1 bubble inserted
```

### Register File Internal Forwarding
If WB is writing to a register that ID is reading simultaneously,
the new value is returned immediately — no stall needed.

---

## Architecture

```
        ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐
        │  IF  │→ │  ID  │→ │  EX  │→ │ MEM  │→ │  WB  │
        └──────┘  └──────┘  └──────┘  └──────┘  └──────┘
           ↑         ↑         ↑                     ↓
          PC      Reg File   ALU + FWD Unit      Write Back
                              ↑_________________________|
                              forwarding path
```

---

## Modules

| Module | File | Description |
|---|---|---|
| ALU | mips_pipeline.v | 32-bit ALU — ADD SUB AND OR SLT |
| ALU Control | mips_pipeline.v | Decodes alu_op + funct to ALU ctrl |
| Register File | mips_pipeline.v | 32x32-bit registers with internal forwarding |
| Instruction Memory | mips_pipeline.v | 64-word ROM with preloaded program |
| Data Memory | mips_pipeline.v | 64-word RAM for LW/SW |
| Control Unit | mips_pipeline.v | Generates control signals from opcode |
| Forwarding Unit | mips_pipeline.v | EX and MEM hazard forwarding |
| Hazard Detection | mips_pipeline.v | Load-use stall detection |
| MIPS Pipeline | mips_pipeline.v | Top module wiring all stages |

---

## Program Executed

```
Address 0: ADDI r1, r0, 10   →  r1 = 10
Address 1: ADDI r2, r0, 20   →  r2 = 20
Address 2: ADDI r3, r0, 5    →  r3 = 5
Address 3: ADD  r4, r1, r2   →  r4 = 30  (forwarding from r1, r2)
Address 4: SUB  r5, r4, r3   →  r5 = 25  (forwarding from r4, r3)
Address 5: SW   r5, 0(r0)    →  mem[0] = 25
Address 6: LW   r6, 0(r0)    →  r6 = 25
```

---

## Simulation Output

```
=============================================
  MIPS 5-Stage Pipeline CPU
=============================================
Cyc | PC | r1 | r2 | r3 | r4 | r5 | r6
---------------------------------------------
  0 |  4 |  0 |  0 |  0 |  0 |  0 |  0
  1 |  8 |  0 |  0 |  0 |  0 |  0 |  0
  2 | 12 |  0 |  0 |  0 |  0 |  0 |  0
  3 | 16 |  0 |  0 |  0 |  0 |  0 |  0
  4 | 20 | 10 |  0 |  0 |  0 |  0 |  0
  5 | 24 | 10 | 20 |  0 |  0 |  0 |  0
  6 | 28 | 10 | 20 |  5 |  0 |  0 |  0
  7 | 32 | 10 | 20 |  5 | 30 |  0 |  0
  8 | 36 | 10 | 20 |  5 | 30 | 25 |  0
  9 | 40 | 10 | 20 |  5 | 30 | 25 |  0
 10 | 44 | 10 | 20 |  5 | 30 | 25 | 25
=============================================
  Final Values:
  r1 = 10  (exp 10) ✓
  r2 = 20  (exp 20) ✓
  r3 = 5   (exp  5) ✓
  r4 = 30  (exp 30) ✓
  r5 = 25  (exp 25) ✓
  r6 = 25  (exp 25) ✓
  ALL CORRECT! Pipeline working!
=============================================
```

---

## Pipeline Filling Visualization

The 4-cycle delay at the start is the pipeline filling up — exactly
how real MIPS hardware behaves:

```
Cycle 4  → r1=10  ADDI r1 reaches WB
Cycle 5  → r2=20  ADDI r2 reaches WB
Cycle 6  → r3=5   ADDI r3 reaches WB
Cycle 7  → r4=30  ADD  r4 reaches WB (data forwarding worked)
Cycle 8  → r5=25  SUB  r5 reaches WB (data forwarding worked)
Cycle 10 → r6=25  LW   r6 reaches WB (SW then LW worked)
```

---

## Tools Used

| Tool | Purpose |
|---|---|
| EDA Playground | Online Verilog IDE |
| Icarus Verilog 12.0 | Verilog compiler and simulator |
| EPWave | Online waveform viewer |
| VS Code | Local code editor |
| Git + GitHub | Version control |

---

## How to Run

### On EDA Playground
1. Go to edaplayground.com
2. Paste design file in left box
3. Paste testbench in right box
4. Select Icarus Verilog 12.0, enable EPWave
5. Hit Run

### Locally
```bash
# Install tools
sudo apt install iverilog gtkwave

# Compile and simulate
iverilog -o mips_sim mips_pipeline.v mips_tb.v
vvp mips_sim

# View waveform
gtkwave dump.vcd
```

---

## File Structure

```
mips-pipeline/
├── mips_pipeline.v    # All modules + top level CPU
├── mips_tb.v          # Testbench
└── README.md          # This file
```

---

## Concepts Demonstrated

- 5-stage MIPS pipeline architecture
- Data hazard detection and resolution
- EX and MEM data forwarding paths
- Load-use hazard stall insertion
- Register file internal forwarding
- R-type and I-type instruction execution
- ALU control unit design
- Pipeline register design (IF/ID, ID/EX, EX/MEM, MEM/WB)
- Memory-mapped load and store operations
- Control signal generation

---

## Author

Muniem Amjad
Computer Engineering Student
