# 7-segment demo: "PILIPINAS AGILA32" on the Tiny Tapeout FPGA breakout

The AgilA32 RV32I core runs a short program (tools/build_7seg.py) that writes one character at a time to an output register at address 0xFC.
That register drives `uo_out`: bits 0-6 = segments a-g, bit 7 = dp, which is the demoboard's 7-segment display.
Sequence (one character about 0.33 s at 2 MHz, repeating): P I L I P I N A S A G I L A 3 2, using the same 16 patterns as the ASIC image (N drawn as the roofed n, dp lit for I, A and 2).
The program starts as soon as the bitstream is loaded and the project reset is released.

Status: RUN ON HARDWARE 12 Dec 2026 (Tiny Tapeout FPGA breakout, iCE40UP5K, 2 MHz, set as the board's default project; video recorded). The character table is the same 16 patterns as the ASIC image (roofed N, dp lit on I, A and 2), so the board matches the web simulator; confirmed on the video.
Also: simulated (test/tb_7seg.v: PASS, 40 steps, repeats) and synthesised for the iCE40UP5K (4,146 of 5,280 logic cells, 78 %).
Bitstream resources: about 4,000 of 5,280 logic cells (75 %), about 16.75 MHz maximum (GitHub fpga workflow).

Build and load (OSS CAD Suite environment, tt-support-tools in ~/tt):

    ~/tt/tt_fpga.py harden --name agila32_7seg --top_module tt_um_agila32_core_7seg --source_dir src \
        --source tt_um_agila32_core_7seg.v --source rv32i_core.v --source fpga_core_mem_7seg.v
    ~/tt/tt_fpga.py configure --port /dev/ttyACM0 --upload --name agila32_7seg --set-default --clockrate 2000000

`--set-default` loads it at power-up. If the letters change too fast or slowly, change the clock rate, or rebuild with another
delay: `python3 tools/build_7seg.py 0x14` (delay loop = value << 12 iterations, about 16 clock cycles each).
Regenerate the memory file only with tools/build_7seg.py (src/fpga_core_mem_7seg.v is generated).
Simulation: cd test && iverilog -g2012 -o s.vvp tb_7seg.v ../src/tt_um_agila32_core_7seg.v ../src/rv32i_core.v ../src/fpga_core_mem_7seg.v && vvp s.vvp
