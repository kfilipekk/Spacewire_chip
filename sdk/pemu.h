//tt-pemu from a spacecraft computer: c99, static, no malloc, no stdio.
//a port supplies one function, pemu_xfer_fn, that clocks bytes over spi.
//mirrors host/pemu.py frame for frame; numbers come from pemu_regs.h
#ifndef PEMU_H
#define PEMU_H

#include <stddef.h>
#include <stdint.h>

#include "pemu_regs.h"

#ifdef __cplusplus
extern "C" {
#endif

//bytes a frame is built in before it goes to the callback; longer frames
//go out in pieces with cs held low between them
#ifndef PEMU_CHUNK
#define PEMU_CHUNK 64
#endif
//reads a busy wait makes before it gives up, 0 for never
#ifndef PEMU_POLL_MAX
#define PEMU_POLL_MAX 100000u
#endif

enum {
    PEMU_OK = 0,
    PEMU_EIO = -1,       //the callback failed
    PEMU_EINVAL = -2,    //an argument out of range
    PEMU_EBUSY = -3,     //an engine runs, the write lock stays shut
    PEMU_ETIMEOUT = -4   //a poll ran out
};

//clock n bytes of tx out on mosi, n bytes of miso into rx, cs_n low from
//the first piece of a frame to the piece with end set, then high. returns
//0 on success
typedef int (*pemu_xfer_fn)(void *user, const uint8_t *tx, uint8_t *rx, size_t n, int end);

typedef struct {
    pemu_xfer_fn xfer;
    void *user;
    uint32_t clock_hz;
    uint32_t poll_max;
    uint8_t enabled;     //the engine enables last written
    uint8_t crc_en;      //spi write crc-8 enabled
    uint8_t fpin;        //tmr fault routed to uo[6]
    uint8_t tx[PEMU_CHUNK];
    uint8_t rx[PEMU_CHUNK];
} pemu_t;

//an engine's configuration, host/pemu.py DEFAULTS by pemu_cfg_default
typedef struct {
    uint8_t in_base, out_base, out_count, set_base, set_count;
    uint8_t side_base, side_n, side_opt, jmp_pin, wrap_top, wrap_bottom;
    uint8_t in_right, out_right, push_thresh, pull_thresh, pair;
    uint8_t fjoin_tx, fjoin_rx;
    uint32_t nco_inc, lc_poly;
    uint8_t lc_msb, lc_out, lc_in, lc_nrzi, lc_diff, lc_ones, lc_stuff;
    uint8_t pll_on, pll_p, pll_i;
} pemu_cfg_t;

typedef struct {
    uint8_t tx, rx, f, pc;
} pemu_status_t;

typedef struct {
    uint8_t fault;       //engines named off the vote since the last resync
    uint8_t open;        //the write lock
    uint8_t fault_pin;   //uo[6] carries tmr fault
    uint16_t seu;        //upsets counted, saturating
} pemu_tmr_t;

typedef struct {
    uint8_t en, err, cnt;
} pemu_crc_status_t;

typedef struct {
    uint16_t cnt;
    uint8_t en, mode, auto_kick, presc, fired, safe;
} pemu_wdt_t;

typedef struct {
    uint32_t stamp;      //24.8 clocks
    uint8_t rise;
    uint16_t hits;
} pemu_stamp_t;

void pemu_init(pemu_t *p, pemu_xfer_fn xfer, void *user, uint32_t clock_hz);

//bus. mode is 0 (address counts up), PEMU_CMD_HOLD or PEMU_CMD_FLIP
int pemu_write(pemu_t *p, uint16_t addr, const uint16_t *w, size_t n, uint8_t mode);
int pemu_read(pemu_t *p, uint16_t addr, uint16_t *w, size_t n, uint8_t mode);
int pemu_write1(pemu_t *p, uint16_t addr, uint16_t w);
int pemu_read1(pemu_t *p, uint16_t addr, uint16_t *w);
int pemu_unlock(pemu_t *p);
int pemu_id(pemu_t *p, uint16_t *id);
int pemu_rev(pemu_t *p, uint16_t *rev);
int pemu_cap(pemu_t *p, uint16_t *cap);
int pemu_cap2(pemu_t *p, uint16_t *cap2);

//spi write crc-8 (ecss 0x07), write counter and watchdog
uint8_t pemu_spi_crc8(const uint8_t *d, size_t n, uint8_t crc);
int pemu_spi_crc(pemu_t *p, int on, int clear);
int pemu_spi_crc_status(pemu_t *p, pemu_crc_status_t *st);
int pemu_write_count(pemu_t *p, uint8_t *cnt);
int pemu_write_checked(pemu_t *p, uint16_t addr, const uint16_t *w, size_t n, uint8_t mode);
int pemu_wdt_config(pemu_t *p, uint8_t load, int en, int mode_resync, int auto_kick,
                    unsigned presc);
int pemu_wdt_kick(pemu_t *p);
int pemu_wdt_status(pemu_t *p, pemu_wdt_t *st);
int pemu_set_trim(pemu_t *p, unsigned ch2, unsigned uo3);
int pemu_get_trim(pemu_t *p, uint8_t *ch2, uint8_t *uo3);

//engines
void pemu_cfg_default(pemu_cfg_t *c);
void pemu_cfg_regs(const pemu_cfg_t *c, uint16_t regs[17]);
uint32_t pemu_nco_inc(uint32_t clock_hz, uint32_t rate_hz);
//n up to 2 banks, the bank after e's for a paired engine; c NULL for defaults
int pemu_program(pemu_t *p, unsigned e, const uint16_t *words, size_t n, const pemu_cfg_t *c);
int pemu_start(pemu_t *p, uint8_t mask);
int pemu_stop(pemu_t *p, uint8_t mask);
int pemu_restart(pemu_t *p, unsigned e, unsigned pc);
int pemu_status(pemu_t *p, unsigned e, pemu_status_t *st);
//n words into engine e's tx fifo in one frame
int pemu_push(pemu_t *p, unsigned e, const uint32_t *v, size_t n);
//1 and a word, or 0 when the rx fifo is empty, or an error
int pemu_pop(pemu_t *p, unsigned e, uint32_t *v);
//every word waiting, up to max, in one frame; the count or an error
int pemu_pop_all(pemu_t *p, unsigned e, uint32_t *v, size_t max);

//tmr
int pemu_tmr_mode(pemu_t *p, int on);
int pemu_program_tmr(pemu_t *p, const uint16_t *words, size_t n, unsigned pc, const pemu_cfg_t *c);
int pemu_resync(pemu_t *p, unsigned pc, int run);
int pemu_tmr_status(pemu_t *p, pemu_tmr_t *t);
int pemu_upsets(pemu_t *p, uint16_t *seu);
int pemu_fault_pin(pemu_t *p, int on);
int pemu_inject_fault(pemu_t *p, unsigned copy);

//pins the host drives itself
int pemu_pins(pemu_t *p, uint32_t out, uint32_t dirs, uint32_t od);
int pemu_pin19(pemu_t *p, unsigned pin_a, unsigned pin_b, int mode_and);

//sigma-delta vcxo dac on uo[7]
int pemu_dac_set(pemu_t *p, uint16_t val);
int pemu_dac_ctrl(pemu_t *p, int en, int auto_mode);

//hardware debugger: single step and per-engine 6-bit pc breakpoint
int pemu_step(pemu_t *p, uint8_t mask);
int pemu_bp_hits(pemu_t *p, uint8_t *hits);
int pemu_breakpoint(pemu_t *p, unsigned eng, unsigned pc, int en);

//time unit
int pemu_tdc_pins(pemu_t *p, unsigned pin1, unsigned pin2);
int pemu_tdc_interleave(pemu_t *p, int on);
int pemu_tdc_bg_cal(pemu_t *p, int on);
int pemu_ring_run(pemu_t *p, int on);
int pemu_ring_count(pemu_t *p, uint16_t *cnt);
int pemu_taps(pemu_t *p, uint16_t *cal);
int pemu_recip(pemu_t *p, uint16_t *recip);
//the ring on channel 1, wait() for about a millisecond, taps a clock
int pemu_calibrate(pemu_t *p, void (*wait)(void *), void *user, unsigned pin1, unsigned pin2,
                   uint16_t *taps);
int pemu_last_stamp(pemu_t *p, unsigned ch, pemu_stamp_t *s);
//n raw ring codes off channel ch, rising and falling apart, for a per tap
//table (host/tdc_cal.py); rise and fall hold n each
int pemu_tdc_collect(pemu_t *p, unsigned ch, size_t n, uint8_t *rise, size_t *nrise,
                     uint8_t *fall, size_t *nfall);
//the same off the ring on channel 1, then the channels back on their pins
int pemu_ring_codes(pemu_t *p, size_t n, uint8_t *rise, size_t *nrise, uint8_t *fall,
                    size_t *nfall, unsigned pin1, unsigned pin2);

//dtc on uo[2], host/dtc_cal.py in fixed point: every time is an int32_t of
//femtoseconds, no float anywhere. a channel's code to fs before the sample,
//or NULL for every tap alike from the chip's taps a clock
typedef int32_t (*pemu_ps_fn)(void *user, unsigned ch, unsigned code, unsigned rise);

typedef struct {
    int32_t period;      //a clock
    int32_t base;        //code 0's delay after the clock, modulo a clock
    int32_t w[PEMU_DTC_BITS];  //each stage's weight
} pemu_dtc_t;

int pemu_dtc_write(pemu_t *p, unsigned code);
int32_t pemu_period_fs(uint32_t clock_hz);
int32_t pemu_linear_fs(uint32_t clock_hz, uint16_t cal, unsigned code);
int32_t pemu_circ_mean(const int32_t *xs, size_t n, int32_t period);
//n edges with a code, fs after the clock they left on; out holds n
int pemu_dtc_burst(pemu_t *p, unsigned code, size_t n, pemu_ps_fn ps, void *user, int32_t *out);
//the nine bursts of n edges (n <= 64) through the loop back on channel 1
int pemu_dtc_measure(pemu_t *p, size_t n, pemu_ps_fn ps, void *user, unsigned pin2,
                     pemu_dtc_t *cal);
//the weights from code 0's and each bit's mean, the unwrapping alone
void pemu_dtc_weights(pemu_dtc_t *cal, int32_t base, const int32_t means[PEMU_DTC_BITS]);
int32_t pemu_dtc_delay(const pemu_dtc_t *cal, unsigned code);
unsigned pemu_dtc_best(const pemu_dtc_t *cal, int32_t want);
//units a clock from the weights, and engine 0's pin 4 edges at its
//deadline's fraction with them from then on
unsigned pemu_dtc_units(const pemu_dtc_t *cal);
int pemu_dtc_auto(pemu_t *p, unsigned units, unsigned ch0);
//the test pulse into all three channels, n edges: each channel's mean fs
//after channel 0
int pemu_dtc_skew(pemu_t *p, size_t n, pemu_ps_fn ps, void *user, int32_t skew[3]);

//mil-std-1553b remote terminal words for programs/m1553_rt.pasm
unsigned pemu_m1553_parity(uint16_t word);
uint32_t pemu_m1553_status(unsigned rt, unsigned bits, unsigned gap);
uint32_t pemu_m1553_data(uint16_t word);
unsigned pemu_m1553_rt_define(unsigned rt);

//spacewire rmap crc, ecss-e-st-50-52c annex a, from crc (0 to start)
uint8_t pemu_rmap_crc8(const uint8_t *d, size_t n, uint8_t crc);

#ifdef __cplusplus
}
#endif

#endif
