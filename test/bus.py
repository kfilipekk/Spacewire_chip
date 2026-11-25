#cocotb models of the devices the emulator talks to. each model reads and
#drives single bits of the tt pins, so the same model works on whichever
#pins a program puts the bus on. they sample once per clk, so a bus needs
#at least 4 clocks a bit, which any software protocol will have

import cocotb
from cocotb.triggers import ClockCycles, RisingEdge


class Pins:
    #a vector signal with a shadow copy, so several models can drive
    #different bits of it in the same step without clobbering each other
    def __init__(self, sig, init=0):
        self.sig = sig
        self.shadow = init
        sig.value = init

    def bit(self, i):
        return Bit(self, i)


class Bit:
    def __init__(self, pins, i):
        self.pins, self.i = pins, i

    def get(self):
        v = self.pins.sig.value
        return (int(v) >> self.i) & 1 if v.is_resolvable else 1

    def set(self, b):
        p = self.pins
        p.shadow = (p.shadow | (1 << self.i)) if b else (p.shadow & ~(1 << self.i))
        p.sig.value = p.shadow


class Probe:
    #a read only bit of an output vector, uo_out or uio_out
    def __init__(self, sig, i):
        self.sig, self.i = sig, i

    def get(self):
        v = self.sig.value
        return (int(v) >> self.i) & 1 if v.is_resolvable else 1


class OpenDrain:
    #a wired and line with a pull up. the dut pulls low when its oe bit is
    #set and its out bit is 0, models pull through pull(). the resolved
    #level goes to the in bit, uio_in for the dut
    def __init__(self, clk, line_in, dut_out=None, dut_oe=None):
        self.clk, self.line_in = clk, line_in
        self.dut_out, self.dut_oe = dut_out, dut_oe
        self.lows = set()
        line_in.set(1)
        cocotb.start_soon(self._run())

    def pull(self, who, low):
        (self.lows.add if low else self.lows.discard)(who)
        self._resolve()

    def get(self):
        return self.line_in.get()

    def _resolve(self):
        dut_low = self.dut_oe is not None and self.dut_oe.get() and not self.dut_out.get()
        self.line_in.set(0 if (dut_low or self.lows) else 1)

    async def _run(self):
        while True:
            await RisingEdge(self.clk)
            self._resolve()


class Uart:
    #8n1. send drives tx into the dut, recv decodes what the dut puts on rx
    def __init__(self, clk, bit_clocks, tx=None, rx=None):
        self.clk, self.n, self.tx, self.rx = clk, bit_clocks, tx, rx
        if tx:
            tx.set(1)

    async def send(self, data):
        for byte in data:
            for b in [0] + [(byte >> i) & 1 for i in range(8)] + [1]:
                self.tx.set(b)
                await ClockCycles(self.clk, self.n)

    async def recv(self, count, timeout_bits=200):
        out = bytearray()
        for _ in range(count):
            waited = 0
            while self.rx.get():
                await RisingEdge(self.clk)
                waited += 1
                if waited > timeout_bits * self.n:
                    raise TimeoutError(f"uart: got {bytes(out)!r} of {count}")
            await ClockCycles(self.clk, self.n // 2)
            assert self.rx.get() == 0, "uart: start bit glitch"
            byte = 0
            for i in range(8):
                await ClockCycles(self.clk, self.n)
                byte |= self.rx.get() << i
            await ClockCycles(self.clk, self.n)
            assert self.rx.get() == 1, "uart: framing error"
            out.append(byte)
        return bytes(out)


class SpiTarget:
    #a device on the bus, the emulator is the controller. reply(n, mosi_so_far)
    #gives the byte to shift out as byte n of the transfer. every transfer
    #ends up in self.transfers as (mosi bytes, miso bytes)
    def __init__(self, clk, sclk, mosi, miso, cs, mode=0, reply=lambda n, rx: 0xFF):
        self.clk, self.sclk, self.mosi, self.miso, self.cs = clk, sclk, mosi, miso, cs
        self.cpol, self.cpha = mode >> 1, mode & 1
        self.reply = reply
        self.transfers = []
        miso.set(1)
        cocotb.start_soon(self._run())

    async def _run(self):
        while True:
            while self.cs.get():
                await RisingEdge(self.clk)
            rx, tx, cur, out, nbits = [], [], 0, self.reply(0, b""), 0
            tx.append(out)
            if not self.cpha:
                self.miso.set((out >> 7) & 1)
            last = self.sclk.get()
            while not self.cs.get():
                await RisingEdge(self.clk)
                s = self.sclk.get()
                if s == last:
                    continue
                leading = s != self.cpol
                last = s
                if leading == (not self.cpha):
                    cur = (cur << 1) | self.mosi.get()
                    nbits += 1
                    if nbits % 8 == 0:
                        rx.append(cur & 0xFF)
                        out = self.reply(len(rx), bytes(rx))
                        tx.append(out)
                        if not self.cpha:
                            self.miso.set((out >> 7) & 1)
                else:
                    self.miso.set((out >> (7 - nbits % 8)) & 1)
            self.miso.set(1)
            self.transfers.append((bytes(rx), bytes(tx[:len(rx)])))


class I2cTarget:
    #a register device at addr. a write is [reg, data...], each data byte
    #going to reg, reg+1, ... and a read returns regs from the last reg
    #pointer. every start..stop is logged in self.log
    def __init__(self, clk, scl, sda, addr, regs=None):
        self.clk, self.scl, self.sda, self.addr = clk, scl, sda, addr
        self.regs = regs if regs is not None else {}
        self.ptr = 0
        self.log = []
        cocotb.start_soon(self._run())

    def _drive(self, low):
        self.sda.pull(self, low)

    async def _clk(self):
        #wait for the next scl edge, noting a start or stop on the way
        s, d = self.scl.get(), self.sda.get()
        while True:
            await RisingEdge(self.clk)
            s2, d2 = self.scl.get(), self.sda.get()
            if s and s2 and d != d2:
                return "start" if d2 == 0 else "stop"
            if s2 != s:
                return "rise" if s2 else "fall"
            s, d = s2, d2

    async def _byte_in(self):
        v = 0
        for _ in range(8):
            e = await self._clk()
            while e == "fall":
                e = await self._clk()
            if e in ("start", "stop"):
                return e
            v = (v << 1) | self.sda.get()
        return v

    async def _run(self):
        e = None
        while True:
            if e != "start":
                e = await self._clk()
                if e != "start":
                    continue
            frame, e = [], None
            first = await self._byte_in()
            if isinstance(first, str):
                e = first
                continue
            if first >> 1 != self.addr:
                continue
            frame.append(first)
            read = first & 1
            await self._ack()
            if not read:
                n = 0
                while True:
                    b = await self._byte_in()
                    if isinstance(b, str):
                        e = b
                        break
                    frame.append(b)
                    if n == 0:
                        self.ptr = b
                    else:
                        self.regs[self.ptr] = b
                        self.ptr = (self.ptr + 1) & 0xFF
                    n += 1
                    await self._ack()
            else:
                while True:
                    b = self.regs.get(self.ptr, 0xFF)
                    frame.append(b)
                    self.ptr = (self.ptr + 1) & 0xFF
                    for i in range(8):
                        self._drive(not ((b >> (7 - i)) & 1))
                        e = await self._clk()
                        while e == "rise":
                            e = await self._clk()
                    self._drive(False)
                    e = await self._clk()
                    while e == "fall":
                        e = await self._clk()
                    nack = self.sda.get()
                    e = await self._clk()
                    if nack:
                        break
            self.log.append(bytes(frame))

    async def _ack(self):
        #scl is low after the 8th bit, hold sda low through the 9th clock
        e = await self._clk()
        while e != "fall":
            e = await self._clk()
        self._drive(True)
        e = await self._clk()
        while e != "fall":
            e = await self._clk()
        self._drive(False)
