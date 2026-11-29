#the pc end of fpga/bridge.v: one frame is a length byte and the bytes, with
#cs held low over them, and as many bytes come back. needs pyserial
import serial

from pemu import Pemu


class Bridge:
    def __init__(self, port, baud=115_200):
        self.s = serial.Serial(port, baud, timeout=1)

    def xfer(self, frame):
        if not 0 < len(frame) < 256:
            raise ValueError("a frame is 1 to 255 bytes")
        self.s.write(bytes([len(frame)]) + bytes(frame))
        got = self.s.read(len(frame))
        if len(got) != len(frame):
            raise IOError("bridge sent back %d of %d bytes" % (len(got), len(frame)))
        return got


def open_chip(port):
    #the fpga build runs on the tang nano's 27 mhz crystal
    return Pemu(Bridge(port).xfer, clock_hz=27_000_000)


if __name__ == "__main__":
    import sys
    chip = open_chip(sys.argv[1] if len(sys.argv) > 1 else "/dev/ttyUSB1")
    print("id %04x" % chip.id())
