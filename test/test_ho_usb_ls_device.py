#held out trial, usb_ls_device on the rtl in lockstep with the model: the
#usb host model of tools/test_heldout_usb_ls_device.py drives d- and d+,
#the host software reads the receiver's words and queues each reply in one
#flip frame over the real spi port, clk / 8

import importlib.util
import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Lock, RisingEdge

from bus import Pins
from host import FLIP, Host
from lockstep import ENG_BASE, T_PS, Lockstep, Waveform

GL = os.environ.get("GATES") == "yes"
HERE = os.path.dirname(__file__)


def model():
    #the tools module of the same name, loaded by its path
    path = os.path.join(HERE, "..", "tools", "test_heldout_usb_ls_device.py")
    spec = importlib.util.spec_from_file_location("heldout_usb_ls_device_model", path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


async def exchange(dut, slow=0):
    #slow: clocks the host software waits before writing each reply
    u = model()
    from pasm import assemble
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    pins = Pins(dut.ui_in)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    ls = Lockstep(dut, Host(dut, pins), Waveform(init=1 << u.DM))
    await ls.program(0, u.src("usb_ls_dev_tx"), **u.TX_CFG)
    await ls.program(2, u.src("usb_ls_dev_rx"), **u.RX_CFG)
    await ls.xor(u.DM, u.DP)
    await ls.pins(out=1 << u.DM)
    fw = u.Firmware()
    for burst in fw.start():
        for w in burst:
            await ls.push(0, w)
    host = u.UsbHost(u.get_descriptor(8))
    ls.chip.devices.append(host)
    rx = assemble(u.src("usb_ls_dev_rx"))
    pushes = {a: (w >> 6) & 1 for a, w in enumerate(rx.words) if w >> 13 == 4 and (w >> 7) & 3 == 0}
    seen = dict(conflicts=0, waits=0, tail=None, clocks=0)

    lock = Lock()

    async def write(burst, delay):
        #one flip frame a reply, after the host software's delay
        if delay:
            await ClockCycles(dut.clk, delay)
        body = []
        for w in burst:
            body += [w & 0xFFFF, w >> 16]
        async with lock:
            await ls.h.write(ENG_BASE + 8, body, FLIP)

    async def software():
        rx_lo = ENG_BASE + 0x20 * 2 + 10
        while True:
            await RisingEdge(dut.clk)
            if not int(dut.uo_out.value) >> 1 & 1:
                continue
            async with lock:
                lo, hi = await ls.h.read(rx_lo, 2)
            for burst in fw.word(lo | (hi << 16)):
                if slow:
                    cocotb.start_soon(write(burst, slow))
                else:
                    await write(burst, 0)

    def until():
        chip = ls.chip
        seen["clocks"] += 1
        if host.driving and chip.dirs & u.BUS:
            seen["conflicts"] += 1
        seen["waits"] += u.rx_waiting(chip, pushes)
        if host.done and seen["tail"] is None:
            seen["tail"] = chip.n + 20 * u.BIT
        return seen["tail"] is not None and chip.n >= seen["tail"]

    await ls.run(60000, host=software, until=until)
    info = dict(conflicts=seen["conflicts"], waits=seen["waits"], clocks=seen["clocks"])
    dut._log.info(u.summary(host, fw, info))
    assert host.errors == [] and fw.errors == [], (host.errors, fw.errors)
    assert host.done and (host.naks > 0) == bool(slow)
    assert fw.requests == [u.get_descriptor(8)]
    assert bytes(host.got) == u.DEVICE_DESC[:8]
    assert [w for w, _ in host.turns if w != "NAK"] == ["ACK", "DATA1", "ACK"]
    for w, c in host.turns:
        assert u.TURN_MIN * u.BIT <= c <= u.TURN_MAX * u.BIT, (w, c)
    assert info["conflicts"] == 0 and info["waits"] == 0
    assert [p for _, p in fw.packets] == [p for _, p, _ in host.log]
    if u.have_sigrok():
        path = os.path.join(HERE, "sim_build", "heldout_usb_ls_device.vcd")
        u.trace_to_vcd(ls.chip.trace, u.USB_PINS, path)
        got = u.sigrok_fields(path)
        assert got == sum((u.fields(pk) for _, pk, _ in host.log), []), got
        assert u.decode(path, u.USB_DEC[0], "usb_signalling=error") == []
        names = [t[5:] for t in got if t.startswith("PID: ")]
        dut._log.info(f"sigrok on the lockstep trace: {len(names)} packets, {' '.join(names)}")


@cocotb.test(skip=GL)
async def usb_ls_device_get_descriptor(dut):
    await exchange(dut)


@cocotb.test(skip=GL)
async def usb_ls_device_naks_until_queued(dut):
    #the host software 100 us late with each reply: naks from the empty fifo
    await exchange(dut, slow=6000)
