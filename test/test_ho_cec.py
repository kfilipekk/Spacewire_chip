#heldout protocol cec on the rtl in lockstep with the model, a follower
#device that acks the frame

import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

from host import Host
from bus import Pins
from lockstep import Lockstep, T_PS, Waveform

GL = os.environ.get("GATES") == "yes"
HERE = os.path.dirname(__file__)
PIN = 10
TICK = 16


def prog(name):
    return open(os.path.join(HERE, "..", "programs", name + ".pasm")).read()


def block(byte, eom, start=False):
    return (int(start) << 31) | ((byte & 0xFF) << 23) | (int(eom) << 22)


class CecFollower:
    #same follower as tools/test_heldout_cec.py
    def __init__(self, pin, addr, tick=TICK):
        self.pin, self.addr, self.tick = pin, addr, tick
        self.prev = 1
        self.fall = None
        self.ev1 = None
        self.ev2 = None
        self.drive_from = None
        self.drive_until = None
        self.frames = []
        self.bytes = []
        self.eoms = []
        self.acks = []
        self.bits = []
        self.cur = 0
        self.bit_count = 0
        self.state = "wait"

    def holding(self, n):
        return (self.drive_from is not None and self.drive_from <= n < self.drive_until)

    def _start(self):
        self.bytes, self.eoms, self.acks = [], [], []
        self.cur, self.bit_count = 0, 0
        self.state = "bits"

    def _bit(self, bit):
        self.bits.append(bit)
        if self.state == "bits":
            self.cur = (self.cur << 1) | bit
            self.bit_count += 1
            if self.bit_count == 8:
                self.bytes.append(self.cur)
                self.cur, self.bit_count = 0, 0
                self.state = "eom"
        elif self.state == "eom":
            self.eoms.append(bit)
            dest = self.bytes[0] & 0x0F if self.bytes else -1
            ack = dest == self.addr and self.addr != 0x0F
            self.acks.append(ack)
            if ack:
                ack_start = self.fall + 24 * self.tick
                self.drive_from = ack_start
                self.drive_until = ack_start + 15 * self.tick
            if bit:
                self.frames.append((list(self.bytes), list(self.eoms), list(self.acks)))
                self.state = "wait"
            else:
                self.state = "bits"
            self.cur, self.bit_count = 0, 0

    def drive(self, n, pad):
        bus = (pad >> self.pin) & 1
        if self.drive_until is not None and n > self.drive_until:
            self.drive_from = self.drive_until = None
        if self.ev1 is not None and n >= self.ev1:
            self.ev1 = None
            if bus:
                self._bit(1)
            else:
                self.ev2 = self.fall + 20 * self.tick
        if self.ev2 is not None and n >= self.ev2:
            self.ev2 = None
            if bus:
                self._bit(0)
            else:
                self._start()
        if self.prev and not bus and not self.holding(n) and self.drive_from is None:
            self.fall = n
            self.ev1 = n + round(10.5 * self.tick)
            self.ev2 = None
        self.prev = bus
        low = self.holding(n)
        return 1 << self.pin, (0 if low else 1) << self.pin


async def setup(dut, wave=None):
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    pins = Pins(dut.ui_in)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    return Lockstep(dut, Host(dut, pins), wave)


@cocotb.test(skip=GL)
async def cec_initiator_lockstep(dut):
    pin = PIN
    ls = await setup(dut, Waveform(init=1 << pin))
    dev = CecFollower(pin, 4, TICK)
    ls.chip.devices.append(dev)
    await ls.program(0, prog("cec"), pair=True, out_base=pin, set_base=pin, in_base=pin,
                     out_count=1, set_count=1, out_right=False, in_right=False,
                     nco_inc=(1 << 32) // TICK)
    await ls.pins(out=1 << pin, dirs=1 << pin, od=1 << pin)
    await ls.push(0, block(0x14, 0, start=True))
    await ls.push(0, block(0x36, 1))
    got = await ls.run((45 + 240 * 2 + 60) * TICK, drain=0)
    assert got == [0, 0], got
    assert dev.frames == [([0x14, 0x36], [0, 1], [True, True])], dev.frames
    dut._log.info(f"cec frame {dev.frames[0]}")
