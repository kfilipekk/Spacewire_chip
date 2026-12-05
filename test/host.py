#the host side of the spi bus, what the rp2350 on the demo board does
from cocotb.triggers import ClockCycles

from bus import Probe

HOLD, FLIP = 0x40, 0x20
LOCK = 0x801B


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

    #mode in the command byte: HOLD keeps the address, FLIP alternates
    #lo and hi of a 32 bit register, so a fifo streams in one frame
    async def write(self, addr, words, mode=0):
        body = [x for w in words for x in (w >> 8, w & 0xFF)]
        await self._frame([mode, addr >> 8, addr & 0xFF], body)

    async def read(self, addr, n, mode=0):
        got = await self._frame([0x80 | mode, addr >> 8, addr & 0xFF, 0x00], [0] * (2 * n))
        return [(got[2 * i] << 8) | got[2 * i + 1] for i in range(n)]

    async def unlock(self):
        #the write lock on programs and configuration, 0xa5 then 0x5a
        await self.write(LOCK, [0xA5, 0x5A], HOLD)
