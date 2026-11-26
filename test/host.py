#the host side of the spi bus, what the rp2350 on the demo board does
from cocotb.triggers import ClockCycles

from bus import Probe


class Host:
    def __init__(self, dut, pins, half=4):
        self.clk = dut.clk
        self.sck, self.mosi, self.cs = pins.bit(0), pins.bit(1), pins.bit(2)
        self.miso = Probe(dut.uo_out, 0)
        self.h = half
        self.sck.set(0)
        self.cs.set(1)

    async def _byte(self, out):
        got = 0
        for i in range(8):
            self.mosi.set((out >> (7 - i)) & 1)
            await ClockCycles(self.clk, self.h)
            self.sck.set(1)
            got = (got << 1) | self.miso.get()
            await ClockCycles(self.clk, self.h)
            self.sck.set(0)
        return got

    async def _frame(self, head, body):
        self.cs.set(0)
        await ClockCycles(self.clk, self.h)
        for b in head:
            await self._byte(b)
        got = [await self._byte(b) for b in body]
        await ClockCycles(self.clk, self.h)
        self.cs.set(1)
        await ClockCycles(self.clk, 2 * self.h)
        return got

    async def write(self, addr, words):
        body = [x for w in words for x in (w >> 8, w & 0xFF)]
        await self._frame([0x00, addr >> 8, addr & 0xFF], body)

    async def read(self, addr, n):
        got = await self._frame([0x80, addr >> 8, addr & 0xFF, 0x00], [0] * (2 * n))
        return [(got[2 * i] << 8) | got[2 * i + 1] for i in range(n)]
