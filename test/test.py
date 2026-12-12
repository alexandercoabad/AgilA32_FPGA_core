import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_project(dut):
    # 100 ns clock (10 MHz): the demo only needs a clock; real hardware runs it at 2 MHz
    clock = Clock(dut.clk, 100, unit="ns")
    cocotb.start_soon(clock.start())

    # Reset the design
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    # The AgilA32 core runs its demo program; the first character P (0x73) must appear on the 7-segment
    # outputs within a few dozen clock cycles (the character then stays for ~0.3 s at 2 MHz).
    await ClockCycles(dut.clk, 100)
    assert dut.uo_out.value == 0x73, f"expected P (0x73) on uo_out, got {dut.uo_out.value}"
    dut._log.info("uo_out shows P (0x73): the RV32I core is running the 7-segment demo")
