#checks the bus models against small reference controllers written here,
#so a failing protocol test points at the design and not the model. it all
#runs on the ui_in bits, the dut is not involved

import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

from bus import I2cTarget, OpenDrain, Pins, SpiTarget, Uart

GL = os.environ.get("GATES") == "yes"


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 20, unit="ns").start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    pins = Pins(dut.ui_in)
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    return pins


@cocotb.test(skip=GL)
async def uart_loops_back(dut):
    pins = await start(dut)
    line = pins.bit(0)
    u = Uart(dut.clk, 8, tx=line, rx=line)
    msg = b"\x00\x55\xa5\xff hello"
    rx = cocotb.start_soon(u.recv(len(msg)))
    await u.send(msg)
    assert await rx == msg


async def spi_xfer(clk, sclk, mosi, cs, mode, data, half=4):
    #reference controller, half clocks per sclk phase
    cpol, cpha = mode >> 1, mode & 1
    sclk.set(cpol)
    cs.set(0)
    await ClockCycles(clk, half)
    for byte in data:
        for i in range(8):
            bit = (byte >> (7 - i)) & 1
            if not cpha:
                mosi.set(bit)
            await ClockCycles(clk, half)
            sclk.set(1 - cpol)
            if cpha:
                mosi.set(bit)
            await ClockCycles(clk, half)
            sclk.set(cpol)
    await ClockCycles(clk, half)
    cs.set(1)
    await ClockCycles(clk, half)


@cocotb.test(skip=GL)
async def spi_target_all_modes(dut):
    pins = await start(dut)
    sclk, mosi, miso, cs = (pins.bit(i) for i in range(4))
    cs.set(1)
    t = SpiTarget(dut.clk, sclk, mosi, miso, cs,
                  reply=lambda n, rx: [0xA5, 0x3C, 0x81][n % 3])
    for mode in range(4):
        t.cpol, t.cpha = mode >> 1, mode & 1
        await spi_xfer(dut.clk, sclk, mosi, cs, mode, b"\x9f\x00\x00")
        mosi_got, miso_sent = t.transfers[-1]
        assert mosi_got == b"\x9f\x00\x00", (mode, mosi_got)
        assert miso_sent == bytes([0xA5, 0x3C, 0x81]), (mode, miso_sent)


class I2cController:
    #reference bit bang controller, scl push pull, sda on the open drain line
    def __init__(self, clk, scl, sda, half=6):
        self.clk, self.scl, self.sda, self.h = clk, scl, sda, half
        scl.set(1)

    async def _w(self):
        await ClockCycles(self.clk, self.h)

    async def start(self):
        self.sda.pull(self, False)
        self.scl.set(1)
        await self._w()
        self.sda.pull(self, True)
        await self._w()
        self.scl.set(0)
        await self._w()

    async def stop(self):
        self.sda.pull(self, True)
        await self._w()
        self.scl.set(1)
        await self._w()
        self.sda.pull(self, False)
        await self._w()

    async def _bit(self, b):
        self.sda.pull(self, not b)
        await self._w()
        self.scl.set(1)
        await self._w()
        got = self.sda.get()
        self.scl.set(0)
        await self._w()
        return got

    async def write(self, byte):
        for i in range(8):
            await self._bit((byte >> (7 - i)) & 1)
        return await self._bit(1) == 0  #ack

    async def read(self, ack):
        v = 0
        for _ in range(8):
            v = (v << 1) | await self._bit(1)
        await self._bit(0 if ack else 1)
        return v


@cocotb.test(skip=GL)
async def i2c_target_write_then_read(dut):
    pins = await start(dut)
    scl = pins.bit(0)
    sda = OpenDrain(dut.clk, pins.bit(1))
    t = I2cTarget(dut.clk, scl, sda, addr=0x50, regs={})
    c = I2cController(dut.clk, scl, sda)

    await c.start()
    assert await c.write(0x50 << 1)
    assert await c.write(0x10)
    assert await c.write(0xDE)
    assert await c.write(0xAD)
    await c.stop()
    assert t.regs == {0x10: 0xDE, 0x11: 0xAD}, t.regs

    #pointer write, repeated start, read two back
    await c.start()
    assert await c.write(0x50 << 1)
    assert await c.write(0x10)
    await c.start()
    assert await c.write((0x50 << 1) | 1)
    got = [await c.read(True), await c.read(False)]
    await c.stop()
    assert got == [0xDE, 0xAD], got

    #a different address is not acked
    await c.start()
    assert not await c.write(0x51 << 1)
    await c.stop()
