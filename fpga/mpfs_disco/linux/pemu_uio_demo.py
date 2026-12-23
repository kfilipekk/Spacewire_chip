#!/usr/bin/env python3
#drive pemu directly from polarfire soc linux (mode b) over /dev/uio* (generic-uio
#at fic_0 0x60020000) or /dev/mem fallback, zero external mcu needed.
#compatible with host/pemu.py register map and host/flight_recorder.py.
import argparse
import glob
import mmap
import os
import struct
import sys

BASE_DEFAULT = 0x60020000
SPAN = 0x40000  #256 kb (16-bit word address << 2)


def find_uio(name="pemu-axil"):
    for p in sorted(glob.glob("/sys/class/uio/uio*/name")):
        if open(p, encoding="utf-8").read().strip() == name:
            return "/dev/" + os.path.basename(os.path.dirname(p))
    return None


class PemuMmio:
    def __init__(self, dev=None, base=BASE_DEFAULT):
        if dev is None:
            dev = find_uio()
        if dev:
            self.fd = os.open(dev, os.O_RDWR | os.O_SYNC)
            self.mm = mmap.mmap(self.fd, SPAN, mmap.MAP_SHARED,
                                mmap.PROT_READ | mmap.PROT_WRITE, offset=0)
            self.source = dev
        else:
            self.fd = os.open("/dev/mem", os.O_RDWR | os.O_SYNC)
            self.mm = mmap.mmap(self.fd, SPAN, mmap.MAP_SHARED,
                                mmap.PROT_READ | mmap.PROT_WRITE, offset=base)
            self.source = f"/dev/mem@0x{base:08x}"

    def rd(self, addr):
        off = (addr & 0xFFFF) << 2
        return struct.unpack_from("<I", self.mm, off)[0] & 0xFFFF

    def wr(self, addr, val):
        off = (addr & 0xFFFF) << 2
        struct.pack_into("<I", self.mm, off, val & 0xFFFF)

    def close(self):
        self.mm.close()
        os.close(self.fd)


def main():
    ap = argparse.ArgumentParser(description="polarfire soc linux mmio probe for pemu")
    ap.add_argument("--dev", default=None, help="explicit /dev/uioN path")
    ap.add_argument("--base", type=lambda x: int(x, 0), default=BASE_DEFAULT)
    ap.add_argument("--bist", type=int, choices=(0, 1, 2), default=None,
                    help="run live [s0] tmr bist fault injection on copy 0..2")
    args = ap.parse_args()

    m = PemuMmio(args.dev, args.base)
    try:
        cid = m.rd(0x8000)
        rev = m.rd(0x8002)
        cap = m.rd(0x8003)
        cap2 = m.rd(0x8009)
        print(f"source={m.source} id=0x{cid:04x} rev=0x{rev:04x} cap=0x{cap:04x} cap2=0x{cap2:04x}")
        if cid != 0xC10C:
            sys.exit(f"unexpected chip id 0x{cid:04x}")
        m.wr(0x8001, 0xBEEF)
        assert m.rd(0x8001) == 0xBEEF, "scratch readback failed"
        if args.bist is not None:
            m.wr(0x8010, 1 << 4)
            m.wr(0x8018, 0x0003)  #tmr=1, fault_pin=1
            seu0 = m.rd(0x801A)
            m.wr(0x8018, 0x0003 | ((args.bist + 1) << 12))
            st = m.rd(0x8018)
            seu1 = m.rd(0x801A)
            print(f"bist copy={args.bist}: tmr_reg=0x{st:04x} fault=0b{(st >> 4) & 7:03b} seu={seu0}->{seu1}")
            m.wr(0x8019, 0x0000)  #resync clear
            print(f"after resync: tmr_reg=0x{m.rd(0x8018):04x}")
    finally:
        m.close()


if __name__ == "__main__":
    main()
