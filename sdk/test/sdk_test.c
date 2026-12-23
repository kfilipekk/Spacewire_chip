//drives the sdk for tools/test_sdk.py. every spi piece goes out on stdout
//as "x <end> <hex>" and its miso comes back on stdin, so a device in
//python answers both this and host/pemu.py; results go out as "r ..."
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "pemu.h"

static int xfer(void *user, const uint8_t *tx, uint8_t *rx, size_t n, int end)
{
    char line[2 * PEMU_CHUNK + 8];
    size_t i;
    (void)user;
    printf("x %d ", end);
    for (i = 0; i < n; i++)
        printf("%02x", tx[i]);
    printf("\n");
    fflush(stdout);
    if (!fgets(line, sizeof line, stdin) || strlen(line) < 2 * n)
        return 1;
    for (i = 0; i < n; i++) {
        unsigned v;
        sscanf(line + 2 * i, "%2x", &v);
        rx[i] = (uint8_t)v;
    }
    return 0;
}

static void nowait(void *user)
{
    (void)user;
}

#define CHECK(x) do { int e_ = (x); if (e_ < 0) { printf("r err %d %s\n", e_, #x); return 1; } } while (0)

//the scripted sequence, the same calls as seq() in tools/test_sdk.py
static int seq(pemu_t *p, const uint16_t *prog, size_t n)
{
    pemu_cfg_t c;
    pemu_status_t st;
    pemu_tmr_t t;
    pemu_stamp_t s;
    pemu_crc_status_t cs;
    pemu_wdt_t wdt;
    uint32_t v[40], got[8];
    uint16_t id, rev, cap, cap2, taps, seu, rcnt, two[64], chk[3];
    uint8_t rise[6], fall[6], hits, wcnt, tch2, tuo3;
    size_t nr, nf, i;
    int k;

    CHECK(pemu_id(p, &id));
    printf("r id %u\n", id);
    CHECK(pemu_rev(p, &rev));
    CHECK(pemu_cap(p, &cap));
    CHECK(pemu_cap2(p, &cap2));
    printf("r rev %u %u %u\n", rev, cap, cap2);
    CHECK(pemu_unlock(p));
    pemu_cfg_default(&c);
    c.in_base = 3; c.out_base = 4; c.out_count = 2; c.set_base = 5; c.set_count = 3;
    c.side_base = 6; c.side_n = 1; c.side_opt = 1; c.jmp_pin = 7; c.wrap_top = 11;
    c.wrap_bottom = 2; c.in_right = 0; c.out_right = 1; c.push_thresh = 8;
    c.pull_thresh = 16; c.fjoin_tx = 1; c.fjoin_rx = 0;
    c.nco_inc = pemu_nco_inc(60000000, 115200);
    c.lc_poly = 0x4599u << 17; c.lc_msb = 1; c.lc_out = 1; c.lc_in = 1; c.lc_nrzi = 1;
    c.lc_diff = 1; c.lc_ones = 1; c.lc_stuff = 5; c.pll_on = 1; c.pll_p = 2; c.pll_i = 8;
    CHECK(pemu_program(p, 0, prog, n, &c));
    //paired, into bank 2 and on into bank 0
    for (i = 0; i < 64; i++)
        two[i] = prog[i % n];
    pemu_cfg_default(&c);
    c.pair = 1;
    CHECK(pemu_program(p, 2, two, n + 32 > 64 ? 64 : n + 32, &c));
    CHECK(pemu_start(p, 1));
    for (i = 0; i < 40; i++)
        v[i] = 0x01000193u * (uint32_t)(i + 1);
    CHECK(pemu_push(p, 0, v, 2));
    CHECK(pemu_push(p, 0, v, 40));
    k = pemu_pop(p, 0, got);
    CHECK(k);
    printf("r pop %d %lu\n", k, (unsigned long)got[0]);
    k = pemu_pop_all(p, 0, got, 8);
    CHECK(k);
    printf("r pop_all");
    for (i = 0; i < (size_t)k; i++)
        printf(" %lu", (unsigned long)got[i]);
    printf("\n");
    CHECK(pemu_restart(p, 0, 3));
    CHECK(pemu_status(p, 1, &st));
    printf("r status %u %u %u %u\n", st.tx, st.rx, st.f, st.pc);
    CHECK(pemu_stop(p, 0x7));
    CHECK(pemu_tmr_mode(p, 1));
    CHECK(pemu_fault_pin(p, 1));
    CHECK(pemu_program_tmr(p, prog, n, 2, 0));
    CHECK(pemu_inject_fault(p, 1));
    CHECK(pemu_tmr_status(p, &t));
    printf("r tmr %u %u %u %u\n", t.fault, t.seu, t.open, t.fault_pin);
    CHECK(pemu_upsets(p, &seu));
    printf("r seu %u\n", seu);
    CHECK(pemu_resync(p, 5, 0));
    CHECK(pemu_fault_pin(p, 0));
    CHECK(pemu_tmr_mode(p, 0));
    CHECK(pemu_pins(p, 0x3fff0u, 0x3fc00u, 0x30000u));
    CHECK(pemu_calibrate(p, nowait, 0, 2, 3, &taps));
    printf("r taps %u\n", taps);
    CHECK(pemu_last_stamp(p, 2, &s));
    printf("r stamp %lu %u %u\n", (unsigned long)s.stamp, s.rise, s.hits);
    CHECK(pemu_ring_codes(p, 6, rise, &nr, fall, &nf, 2, 3));
    printf("r rise");
    for (i = 0; i < nr; i++)
        printf(" %u", rise[i]);
    printf("\nr fall");
    for (i = 0; i < nf; i++)
        printf(" %u", fall[i]);
    printf("\n");
    CHECK(pemu_dtc_write(p, 77));
    CHECK(pemu_dtc_write(p, 200));
    CHECK(pemu_dtc_auto(p, 123, 1));
    CHECK(pemu_pin19(p, 5, 6, 0));
    CHECK(pemu_pin19(p, 10, 17, 1));
    CHECK(pemu_dac_set(p, 0x8000u));
    CHECK(pemu_dac_ctrl(p, 1, 0));
    CHECK(pemu_dac_ctrl(p, 1, 1));
    CHECK(pemu_dac_ctrl(p, 0, 0));
    CHECK(pemu_breakpoint(p, 0, 12, 1));
    CHECK(pemu_breakpoint(p, 2, 63, 0));
    CHECK(pemu_step(p, 0x5u));
    CHECK(pemu_bp_hits(p, &hits));
    printf("r bp_hits %u\n", hits);
    //seed bit 15 so rmw helpers must mask it off
    CHECK(pemu_write1(p, (uint16_t)(PEMU_TIME + PEMU_TU_DTC), 0x852au));
    CHECK(pemu_tdc_interleave(p, 1));
    CHECK(pemu_tdc_interleave(p, 0));
    CHECK(pemu_write1(p, (uint16_t)(PEMU_TIME + PEMU_TU_DTC), 0x8d2au));
    CHECK(pemu_tdc_bg_cal(p, 1));
    CHECK(pemu_tdc_bg_cal(p, 0));
    //v3.2-v3.4: trim, watchdog, ring_run/ring_count, write_checked, spi crc-8
    CHECK(pemu_set_trim(p, 5, 9));
    CHECK(pemu_get_trim(p, &tch2, &tuo3));
    printf("r trim %u %u\n", tch2, tuo3);
    CHECK(pemu_wdt_config(p, 42, 1, 0, 1, 2));
    CHECK(pemu_wdt_kick(p));
    CHECK(pemu_wdt_status(p, &wdt));
    printf("r wdt %u %u %u %u %u %u %u\n", wdt.cnt, wdt.en, wdt.mode, wdt.auto_kick,
           wdt.presc, wdt.fired, wdt.safe);
    CHECK(pemu_wdt_config(p, 0, 0, 0, 0, 0));
    CHECK(pemu_write1(p, (uint16_t)(PEMU_TIME + PEMU_TU_DTC), 0x852au));
    CHECK(pemu_ring_run(p, 1));
    CHECK(pemu_ring_count(p, &rcnt));
    printf("r ring_cnt %u\n", rcnt);
    CHECK(pemu_ring_run(p, 0));
    chk[0] = 0x1234u; chk[1] = 0x5678u; chk[2] = 0x9abcu;
    CHECK(pemu_write_checked(p, PEMU_SCRATCH, chk, 3, PEMU_CMD_HOLD));
    CHECK(pemu_write_count(p, &wcnt));
    printf("r wr_cnt %u\n", wcnt);
    CHECK(pemu_spi_crc(p, 1, 1));
    CHECK(pemu_write_checked(p, PEMU_SCRATCH, chk, 3, PEMU_CMD_HOLD));
    CHECK(pemu_spi_crc_status(p, &cs));
    printf("r spi_crc %u %u %u\n", cs.en, cs.err, cs.cnt);
    CHECK(pemu_spi_crc(p, 0, 0));
    return 0;
}

//the dtc on the model: the weights and the skew
static int dtc(pemu_t *p)
{
    pemu_dtc_t cal;
    int32_t sk[3];
    unsigned k;
    CHECK(pemu_dtc_measure(p, 8, 0, 0, 0, &cal));
    printf("r base %ld\nr w", (long)cal.base);
    for (k = 0; k < PEMU_DTC_BITS; k++)
        printf(" %ld", (long)cal.w[k]);
    printf("\nr units %u\n", pemu_dtc_units(&cal));
    CHECK(pemu_dtc_skew(p, 4, 0, 0, sk));
    printf("r skew %ld %ld %ld\n", (long)sk[0], (long)sk[1], (long)sk[2]);
    return 0;
}

//the dtc math alone on stdin: "clock", then code 0's and each bit's edges
//as "n fs..." lines, then "m want..." for best codes
static int math(void)
{
    pemu_dtc_t cal;
    int32_t xs[64], base = 0, means[PEMU_DTC_BITS];
    unsigned long clock;
    long want;
    int b, n, i;
    if (scanf("%lu", &clock) != 1)
        return 1;
    cal.period = pemu_period_fs((uint32_t)clock);
    for (b = 0; b <= PEMU_DTC_BITS; b++) {
        long x;
        if (scanf("%d", &n) != 1 || n < 1 || n > 64)
            return 1;
        for (i = 0; i < n; i++) {
            if (scanf("%ld", &x) != 1)
                return 1;
            xs[i] = (int32_t)x;
        }
        if (b)
            means[b - 1] = pemu_circ_mean(xs, (size_t)n, cal.period);
        else
            base = pemu_circ_mean(xs, (size_t)n, cal.period);
    }
    pemu_dtc_weights(&cal, base, means);
    printf("r base %ld\nr w", (long)cal.base);
    for (b = 0; b < PEMU_DTC_BITS; b++)
        printf(" %ld", (long)cal.w[b]);
    printf("\nr units %u\nr best", pemu_dtc_units(&cal));
    while (scanf("%ld", &want) == 1)
        printf(" %u", pemu_dtc_best(&cal, (int32_t)want));
    printf("\n");
    return 0;
}

int main(int argc, char **argv)
{
    pemu_t p;
    uint16_t prog[64];
    size_t n = 0;
    int i;
    pemu_init(&p, xfer, 0, 60000000);
    if (argc > 1 && !strcmp(argv[1], "seq")) {
        for (i = 2; i < argc && n < 64; i++)
            prog[n++] = (uint16_t)strtoul(argv[i], 0, 16);
        return seq(&p, prog, n);
    }
    if (argc > 1 && !strcmp(argv[1], "dtc"))
        return dtc(&p);
    if (argc > 1 && !strcmp(argv[1], "math"))
        return math();
    if (argc > 1 && !strcmp(argv[1], "crc")) {
        //each argument as hex bytes
        for (i = 2; i < argc; i++) {
            uint8_t d[512];
            size_t k, len = strlen(argv[i]) / 2;
            for (k = 0; k < len && k < sizeof d; k++) {
                unsigned v;
                sscanf(argv[i] + 2 * k, "%2x", &v);
                d[k] = (uint8_t)v;
            }
            printf("r crc %u\n", pemu_rmap_crc8(d, len, 0));
        }
        return 0;
    }
    if (argc > 1 && !strcmp(argv[1], "words")) {
        //nco increments, then 1553 words for every rt and some data
        static const unsigned long rates[] = {9600, 115200, 1000000, 10000000, 30000000, 59999999};
        for (i = 0; i < 6; i++)
            printf("r nco %lu %lu\n", rates[i], (unsigned long)pemu_nco_inc(60000000, (uint32_t)rates[i]));
        for (i = 0; i < 32; i++)
            printf("r m1553 %d %lu %lu %u\n", i, (unsigned long)pemu_m1553_status((unsigned)i, 0x5a5u ^ (unsigned)i, (unsigned)(5 + i % 15)),
                   (unsigned long)pemu_m1553_data((uint16_t)(0x9e37u * (unsigned)i)), pemu_m1553_rt_define((unsigned)i));
        return 0;
    }
    return 2;
}
