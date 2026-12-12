![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# AgilA32 core FPGA test

FPGA-only per-block test of the AgilA32 RV32I core for the Tiny Tapeout FPGA breakout (Lattice iCE40UP5K).
It is not the ASIC design; the ASIC design is in the main AgilA32 repository and does not fit this FPGA as a whole.



https://github.com/user-attachments/assets/1a185abb-57ce-40a8-98bd-5e6facf1c8ff





- `src/` : top level `tt_um_agila32_core_fpga.v`, the core (`rv32i_core.v`, a copy of the main repository's core with one debug output added) and `fpga_core_mem.v` (block-RAM memory holding the test program)
- `test/` : cocotb test (`make` in `test/`)
- `.github/workflows/fpga.yaml` : builds the FPGA bitstream on every push (download it from the workflow's artifacts)
- `.github/workflows/test.yaml`, `docs.yaml` : simulation and datasheet, as in the Tiny Tapeout template

Measured locally (not on hardware): RTL simulation and post-synthesis simulation pass; about 4,270 of 5,280 logic cells (80%); nextpnr estimates about 16.6 MHz maximum clock, so run it at 12 MHz or lower.
The `gds.yaml` workflow is deliberately not included because this project is not meant for the ASIC flow.

## 7-segment demo
`tt_um_agila32_core_7seg` shows PILIPINAS AGILA32 on the demoboard's 7-segment display from the RV32I core's own program. See `HARDWARE_7SEG.md` (simulated and synthesised; hardware result to be added after it has been run on the board).
