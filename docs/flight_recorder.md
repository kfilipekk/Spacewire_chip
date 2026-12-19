# Flight recorder

`host/flight_recorder.py` turns chip measurements into CCSDS 133.0-B-2
Space Packets for storage and downlink. Standard library only, MicroPython.

## Packet
Primary header 6 bytes: version 0, type 0, secondary header flag 1, 11 bit
APID (0x100 housekeeping, 0x101 events), sequence flags 0b11, 14 bit
sequence count per APID, length = bytes after header minus 1. Secondary
header 6 bytes: CUC time, 4 coarse and 2 fine octets, no P-field. CRC
2 bytes: CRC-16/CCITT-FALSE (0x1021, init 0xFFFF) over the rest.

## Housekeeping payload (22 bytes, big endian)

| off | type | field | off | type | field |
| --- | --- | --- | --- | --- | --- |
| 0 | u8 | tmr mode | 8 | u16 | i2c cap pF x 100 |
| 1 | u8 | engines off vote | 10 | u16 | i2c rise ns |
| 2 | u16 | upset count | 12 | i16 | spw skew ps |
| 4 | u16 | spi crc rejects | 14 | u16 | spw disconnect ns |
| 6 | u8 | wdt fired | 16 | u16 | spw rate kbit/s |
| 7 | u8 | wdt safe | 18 | i32 | time offset ps |

Missing fields go out as all bits one, 0xFF u8 and 0xFFFF u16, and a signed field as its most negative value (-32768 i16, -2^31 i32), since -1 is a real reading.

## Events payload (9 bytes)
Event id u16, severity u8 (0 info, 1 low, 2 medium, 3 high), 48 bit chip
time (6 bytes).

| id | kind | severity | id | kind | severity |
| --- | --- | --- | --- | --- | --- |
| 0x0001 | engine_off | low | 0x0101 | lockup | high |
| 0x0002 | upset_step | medium | 0x0102 | recovery | medium |
| 0x0003 | crc_step | low | 0x0103 | stretch | low |
| 0x0004 | watchdog | high | 0x0104 | nack | low |
| 0x0105 | cap_step | medium | | | |

## Limits
Host software only. Values come from the host modules and the model. No
PUS service acknowledgement or commanding.
