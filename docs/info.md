<!---
This file is used to generate the project datasheet.
-->

## How it works

This project is an FPGA-only test of the RV32I core from the AgilA32 ASIC project. It is not the ASIC design.
The full AgilA32 design (CPU, memory and peripherals, and the PIO block) needs about 12,700 four-input logic
cells and does not fit the iCE40UP5K (5,280 logic cells) on the Tiny Tapeout FPGA breakout, so the design is
tested block by block. This is the first block: the CPU core.

The core runs an 18-check program that exercises the ALU and load/store instructions (SUB, SLL, SLT, SLTU, SRL, SRA, SLTI, SLTIU, XORI, SRAI,
LH, LHU, LB, LBU, BGE, BLTU, BGEU, AUIPC). The program sits in a small block-RAM memory that replaces the ASIC's `mem.v`.
After the program has run, a hardware checker compares registers x3 to x20 with the expected values.

## How to test

Load the bitstream on the Tiny Tapeout FPGA breakout, enable the project and apply reset. After a few hundred clock cycles:

| Output | Meaning |
|---|---|
| `uo[0]` | done: the checker has evaluated |
| `uo[1]` | pass: all 18 checks correct |
| `uo[2]` | fail: at least one check wrong |
| `uo[7]` | heartbeat (toggles slowly while the clock runs) |

Expected result: `uo[0]` and `uo[1]` high, `uo[2]` low.

## External hardware

None.
