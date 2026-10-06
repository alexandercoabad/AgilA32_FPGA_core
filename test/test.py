# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

DONE, PASS, FAIL = 0, 1, 2


async def reset(dut):
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1


@cocotb.test()
async def test_core_selfcheck_passes(dut):
    """The core runs the 18-check ALU/load-store program; the hardware checker must report pass."""
    cocotb.start_soon(Clock(dut.clk, 100, unit="ns").start())
    await reset(dut)

    await ClockCycles(dut.clk, 10)
    assert int(dut.uo_out.value) & (1 << DONE) == 0, "done must not be set before the program has run"

    await ClockCycles(dut.clk, 1000)
    out = int(dut.uo_out.value)
    assert out & (1 << DONE), "checker never finished"
    assert out & (1 << PASS), "one or more of the 18 ALU/load-store checks failed"
    assert not out & (1 << FAIL), "fail flag set"


@cocotb.test()
async def test_unused_bidirectional_pins_are_inputs(dut):
    cocotb.start_soon(Clock(dut.clk, 100, unit="ns").start())
    await reset(dut)
    await ClockCycles(dut.clk, 10)
    assert int(dut.uio_oe.value) == 0
