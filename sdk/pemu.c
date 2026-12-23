//tt-pemu host library in c99, a port of host/pemu.py and host/dtc_cal.py
#include "pemu.h"

#define ENG(e, r) ((uint16_t)(PEMU_ENG_BASE + PEMU_ENG_STRIDE * (e) + (r)))
#define TU(r) ((uint16_t)(PEMU_TIME + (r)))
#define TU_CH(k, r) TU(PEMU_TU_CH_STRIDE * (k) + (r))
#define ALL ((uint8_t)((1u << PEMU_ENGINES) - 1))
#define FIELD(c, f) ((uint16_t)(((c) & PEMU_##f##_MASK) << PEMU_##f##_SHIFT))
#define GET(v, f) (((v) >> PEMU_##f##_SHIFT) & PEMU_##f##_MASK)

void pemu_init(pemu_t *p, pemu_xfer_fn xfer, void *user, uint32_t clock_hz)
{
    p->xfer = xfer;
    p->user = user;
    p->clock_hz = clock_hz;
    p->poll_max = PEMU_POLL_MAX;
    p->enabled = 0;
    p->crc_en = 0;
    p->fpin = 0;
}

//bus

static uint8_t crc8_step(uint8_t crc, uint8_t byte)
{
    unsigned b;
    crc ^= byte;
    for (b = 0; b < 8; b++)
        crc = (uint8_t)((crc & 0x80u) ? (((unsigned)crc << 1) ^ 0x07u) : ((unsigned)crc << 1));
    return crc;
}

uint8_t pemu_spi_crc8(const uint8_t *d, size_t n, uint8_t crc)
{
    //ecss 0x07 crc-8 matching host_spi.vhdl
    size_t i;
    for (i = 0; i < n; i++)
        crc = crc8_step(crc, d[i]);
    return crc;
}

//one frame: the command, the address, a dummy byte on a read, then n
//words out of w16 or w32 (lo then hi) and, on a read, into r16 or r32.
//when crc_en is set, each write word is followed by its ecss 0x07 crc-8
//(over hdr+word for word 0, over word alone after). built PEMU_CHUNK
//bytes at a time with cs held low between them
static int frame(pemu_t *p, uint8_t cmd, uint16_t addr, const uint16_t *w16,
                 const uint32_t *w32, uint16_t *r16, uint32_t *r32, size_t n)
{
    int is_read = (cmd & PEMU_CMD_READ) != 0;
    int with_crc = !is_read && p->crc_en;
    size_t hdr = is_read ? 4 : 3;
    size_t stride = with_crc ? 3 : 2;
    size_t total = hdr + stride * n, g = 0, fill = 0, i;
    uint8_t crc = 0;
    while (g < total) {
        uint8_t b = 0;
        if (g == 0) {
            b = cmd;
            if (with_crc)
                crc = crc8_step(crc, b);
        } else if (g == 1) {
            b = (uint8_t)(addr >> 8);
            if (with_crc)
                crc = crc8_step(crc, b);
        } else if (g == 2) {
            b = (uint8_t)addr;
            if (with_crc)
                crc = crc8_step(crc, b);
        } else if (g >= hdr && !is_read) {
            size_t off = g - hdr;
            size_t k = off / stride, pos = off % stride;
            if (pos == 2) {
                b = crc;
                crc = 0;
            } else {
                uint16_t w = w16 ? w16[k] : (uint16_t)((k & 1) ? w32[k / 2] >> 16 : w32[k / 2]);
                b = pos ? (uint8_t)w : (uint8_t)(w >> 8);
                if (with_crc)
                    crc = crc8_step(crc, b);
            }
        }
        p->tx[fill++] = b;
        g++;
        if (fill == PEMU_CHUNK || g == total) {
            if (p->xfer(p->user, p->tx, p->rx, fill, g == total))
                return PEMU_EIO;
            for (i = 0; i < fill && is_read; i++) {
                size_t at = g - fill + i, k;
                unsigned sh;
                if (at < hdr)
                    continue;
                k = (at - hdr) / 2;
                sh = ((at - hdr) & 1) ? 0 : 8;
                if (r16) {
                    r16[k] = (uint16_t)((r16[k] & ~(0xffu << sh)) | ((unsigned)p->rx[i] << sh));
                } else {
                    sh += (k & 1) ? 16 : 0;
                    r32[k / 2] = (r32[k / 2] & ~((uint32_t)0xffu << sh)) | ((uint32_t)p->rx[i] << sh);
                }
            }
            fill = 0;
        }
    }
    return PEMU_OK;
}

int pemu_write(pemu_t *p, uint16_t addr, const uint16_t *w, size_t n, uint8_t mode)
{
    return frame(p, mode, addr, w, 0, 0, 0, n);
}

int pemu_read(pemu_t *p, uint16_t addr, uint16_t *w, size_t n, uint8_t mode)
{
    return frame(p, (uint8_t)(PEMU_CMD_READ | mode), addr, 0, 0, w, 0, n);
}

int pemu_write1(pemu_t *p, uint16_t addr, uint16_t w)
{
    return pemu_write(p, addr, &w, 1, 0);
}

int pemu_read1(pemu_t *p, uint16_t addr, uint16_t *w)
{
    return pemu_read(p, addr, w, 1, 0);
}

int pemu_unlock(pemu_t *p)
{
    //programs and configuration only take writes after the two keys, and
    //only until an engine runs
    static const uint16_t keys[2] = {PEMU_LOCK_KEY1, PEMU_LOCK_KEY2};
    return pemu_write(p, PEMU_LOCK, keys, 2, PEMU_CMD_HOLD);
}

int pemu_id(pemu_t *p, uint16_t *id)
{
    return pemu_read1(p, PEMU_ID, id);
}

int pemu_rev(pemu_t *p, uint16_t *rev)
{
    return pemu_read1(p, PEMU_REV, rev);
}

int pemu_cap(pemu_t *p, uint16_t *cap)
{
    return pemu_read1(p, PEMU_CAP, cap);
}

int pemu_cap2(pemu_t *p, uint16_t *cap2)
{
    return pemu_read1(p, PEMU_CAP2, cap2);
}

int pemu_spi_crc(pemu_t *p, int on, int clear)
{
    uint16_t v = (uint16_t)(((on ? 1u : 0u) << PEMU_SPI_CRC_EN_BIT) |
                            ((clear ? 1u : 0u) << PEMU_SPI_CRC_ERR_BIT));
    int err = pemu_write1(p, PEMU_SPI_CFG, v);
    if (!err)
        p->crc_en = on ? 1u : 0u;
    return err;
}

int pemu_spi_crc_status(pemu_t *p, pemu_crc_status_t *st)
{
    uint16_t v;
    int err;
    if ((err = pemu_read1(p, PEMU_SPI_CFG, &v)))
        return err;
    st->en = (uint8_t)((v >> PEMU_SPI_CRC_EN_BIT) & 1u);
    st->err = (uint8_t)((v >> PEMU_SPI_CRC_ERR_BIT) & 1u);
    st->cnt = (uint8_t)GET(v, SPI_CRC_CNT);
    return PEMU_OK;
}

int pemu_write_count(pemu_t *p, uint8_t *cnt)
{
    uint16_t v;
    int err;
    if ((err = pemu_read1(p, PEMU_WR_CNT, &v)))
        return err;
    *cnt = (uint8_t)(v & 0xffu);
    return PEMU_OK;
}

int pemu_write_checked(pemu_t *p, uint16_t addr, const uint16_t *w, size_t n, uint8_t mode)
{
    uint8_t c0, c1;
    int err;
    if ((err = pemu_write_count(p, &c0)) || (err = pemu_write(p, addr, w, n, mode)) ||
        (err = pemu_write_count(p, &c1)))
        return err;
    return ((uint8_t)(c1 - c0) == (uint8_t)(n & 0xffu)) ? PEMU_OK : PEMU_EIO;
}

int pemu_wdt_config(pemu_t *p, uint8_t load, int en, int mode_resync, int auto_kick,
                    unsigned presc)
{
    uint16_t v;
    int err;
    if ((err = pemu_write1(p, PEMU_WDT_LOAD, (uint16_t)load)))
        return err;
    v = (uint16_t)(((en ? 1u : 0u) << PEMU_WDT_EN_BIT) |
                   ((mode_resync ? 1u : 0u) << PEMU_WDT_MODE_BIT) |
                   ((auto_kick ? 1u : 0u) << PEMU_WDT_AUTO_BIT) |
                   FIELD(presc, WDT_PRESC));
    return pemu_write1(p, PEMU_WDT_CTRL, v);
}

int pemu_wdt_kick(pemu_t *p)
{
    uint16_t v;
    int err;
    if ((err = pemu_read1(p, PEMU_WDT_CTRL, &v)))
        return err;
    return pemu_write1(p, PEMU_WDT_CTRL, (uint16_t)((v & 0x3fu) | (1u << PEMU_WDT_KICK_BIT)));
}

int pemu_wdt_status(pemu_t *p, pemu_wdt_t *st)
{
    uint16_t w[2];
    int err;
    if ((err = pemu_read(p, PEMU_WDT_LOAD, w, 2, 0)))
        return err;
    st->cnt = w[0];
    st->en = (uint8_t)((w[1] >> PEMU_WDT_EN_BIT) & 1u);
    st->mode = (uint8_t)((w[1] >> PEMU_WDT_MODE_BIT) & 1u);
    st->auto_kick = (uint8_t)((w[1] >> PEMU_WDT_AUTO_BIT) & 1u);
    st->presc = (uint8_t)GET(w[1], WDT_PRESC);
    st->fired = (uint8_t)((w[1] >> PEMU_WDT_FIRED_BIT) & 1u);
    st->safe = (uint8_t)((w[1] >> PEMU_WDT_SAFE_BIT) & 1u);
    return PEMU_OK;
}

int pemu_set_trim(pemu_t *p, unsigned ch2, unsigned uo3)
{
    uint16_t v = (uint16_t)(FIELD(ch2, TRIM_CH2) | FIELD(uo3, TRIM_UO3));
    return pemu_write1(p, PEMU_TRIM, v);
}

int pemu_get_trim(pemu_t *p, uint8_t *ch2, uint8_t *uo3)
{
    uint16_t v;
    int err;
    if ((err = pemu_read1(p, PEMU_TRIM, &v)))
        return err;
    *ch2 = (uint8_t)GET(v, TRIM_CH2);
    *uo3 = (uint8_t)GET(v, TRIM_UO3);
    return PEMU_OK;
}

//engines

void pemu_cfg_default(pemu_cfg_t *c)
{
    static const pemu_cfg_t d = {
        0, 0, 1, 0, 1,
        0, 0, 0, 0, 31, 0,
        1, 1, 32, 32, 0,
        0, 0,
        0, 0,
        0, 0, 0, 0, 0, 0, 0,
        0, 0, 0};
    *c = d;
}

void pemu_cfg_regs(const pemu_cfg_t *c, uint16_t r[17])
{
    unsigned i;
    for (i = 0; i < 17; i++)
        r[i] = 0;
    r[PEMU_IN_BASE_REG] |= FIELD(c->in_base, IN_BASE);
    r[PEMU_OUT_BASE_REG] |= FIELD(c->out_base, OUT_BASE);
    r[PEMU_OUT_COUNT_REG] |= FIELD(c->out_count, OUT_COUNT);
    r[PEMU_SET_BASE_REG] |= FIELD(c->set_base, SET_BASE);
    r[PEMU_SET_COUNT_REG] |= FIELD(c->set_count, SET_COUNT);
    r[PEMU_SIDE_BASE_REG] |= FIELD(c->side_base, SIDE_BASE);
    r[PEMU_SIDE_N_REG] |= FIELD(c->side_n, SIDE_N);
    r[PEMU_SIDE_OPT_REG] |= FIELD(!!c->side_opt, SIDE_OPT);
    r[PEMU_IN_RIGHT_REG] |= FIELD(!!c->in_right, IN_RIGHT);
    r[PEMU_OUT_RIGHT_REG] |= FIELD(!!c->out_right, OUT_RIGHT);
    r[PEMU_PAIR_REG] |= FIELD(!!c->pair, PAIR);
    r[PEMU_JMP_PIN_REG] |= FIELD(c->jmp_pin, JMP_PIN);
    r[PEMU_FJOIN_TX_REG] |= FIELD(!!c->fjoin_tx, FJOIN_TX);
    r[PEMU_FJOIN_RX_REG] |= FIELD(!!c->fjoin_rx, FJOIN_RX);
    r[PEMU_WRAP_BOTTOM_REG] |= FIELD(c->wrap_bottom, WRAP_BOTTOM);
    r[PEMU_WRAP_TOP_REG] |= FIELD(c->wrap_top, WRAP_TOP);
    r[PEMU_PUSH_THRESH_REG] |= FIELD(c->push_thresh, PUSH_THRESH);
    r[PEMU_PULL_THRESH_REG] |= FIELD(c->pull_thresh, PULL_THRESH);
    r[PEMU_ENG_NCO_INCREMENT_LO] = (uint16_t)c->nco_inc;
    r[PEMU_ENG_NCO_INCREMENT_HI] = (uint16_t)(c->nco_inc >> 16);
    r[PEMU_ENG_CRC_POLYNOMIAL_LO] = (uint16_t)c->lc_poly;
    r[PEMU_ENG_CRC_POLYNOMIAL_HI] = (uint16_t)(c->lc_poly >> 16);
    r[PEMU_LC_MSB_REG] |= FIELD(!!c->lc_msb, LC_MSB);
    r[PEMU_LC_OUT_REG] |= FIELD(!!c->lc_out, LC_OUT);
    r[PEMU_LC_IN_REG] |= FIELD(!!c->lc_in, LC_IN);
    r[PEMU_LC_NRZI_REG] |= FIELD(!!c->lc_nrzi, LC_NRZI);
    r[PEMU_LC_DIFF_REG] |= FIELD(!!c->lc_diff, LC_DIFF);
    r[PEMU_LC_ONES_REG] |= FIELD(!!c->lc_ones, LC_ONES);
    r[PEMU_LC_STUFF_REG] |= FIELD(c->lc_stuff, LC_STUFF);
    r[PEMU_PLL_P_REG] |= FIELD(c->pll_p, PLL_P);
    r[PEMU_PLL_I_REG] |= FIELD(c->pll_i, PLL_I);
    r[PEMU_PLL_ON_REG] |= FIELD(!!c->pll_on, PLL_ON);
}

//num / den to the nearest, ties to even as python's round
static int64_t rdiv(int64_t num, int64_t den)
{
    int64_t q, r;
    if (den < 0) {
        num = -num;
        den = -den;
    }
    q = num / den;
    r = num % den;
    if (r < 0) {
        q--;
        r += den;
    }
    if (2 * r > den || (2 * r == den && (q & 1)))
        q++;
    return q;
}

uint32_t pemu_nco_inc(uint32_t clock_hz, uint32_t rate_hz)
{
    //the increment for an nco tick at rate_hz, 2^32 rate / clock rounded
    uint64_t num = (uint64_t)rate_hz << 32, q, r;
    if (!clock_hz)
        return 0;
    q = num / clock_hz;
    r = num % clock_hz;
    if (2 * r > clock_hz || (2 * r == clock_hz && (q & 1)))
        q++;
    return (uint32_t)q;
}

int pemu_program(pemu_t *p, unsigned e, const uint16_t *words, size_t n, const pemu_cfg_t *c)
{
    //words from the assembler, the bank after e's too for a paired one
    pemu_cfg_t d;
    uint16_t r[17];
    size_t at;
    int err;
    if (e >= PEMU_ENGINES || n > 2 * PEMU_BANK_WORDS)
        return PEMU_EINVAL;
    if (p->enabled)
        return PEMU_EBUSY;
    if (!c) {
        pemu_cfg_default(&d);
        c = &d;
    }
    if ((err = pemu_unlock(p)))
        return err;
    for (at = 0; at < n; at += PEMU_BANK_WORDS) {
        size_t k = n - at < PEMU_BANK_WORDS ? n - at : PEMU_BANK_WORDS;
        uint16_t bank = (uint16_t)((e + at / PEMU_BANK_WORDS) % PEMU_ENGINES);
        if ((err = pemu_write(p, (uint16_t)(PEMU_PROG + PEMU_BANK_STRIDE * bank), words + at, k, 0)))
            return err;
    }
    pemu_cfg_regs(c, r);
    if ((err = pemu_write(p, ENG(e, PEMU_ENG_CFG1), r + PEMU_ENG_CFG1,
                          PEMU_ENG_NCO_INCREMENT_HI - PEMU_ENG_CFG1 + 1, 0)))
        return err;
    return pemu_write(p, ENG(e, PEMU_ENG_CRC_POLYNOMIAL_LO), r + PEMU_ENG_CRC_POLYNOMIAL_LO,
                      PEMU_ENG_NCO_LOOP - PEMU_ENG_CRC_POLYNOMIAL_LO + 1, 0);
}

int pemu_start(pemu_t *p, uint8_t mask)
{
    //engines in the mask start on the same clock
    p->enabled = mask;
    return pemu_write1(p, PEMU_ENABLE, mask);
}

int pemu_stop(pemu_t *p, uint8_t mask)
{
    return pemu_start(p, (uint8_t)(p->enabled & ~mask));
}

int pemu_restart(pemu_t *p, unsigned e, unsigned pc)
{
    //the restart strobe is taken on the clock the start pc is written, so
    //it would use the last one: the pc goes in first, then the restart
    uint16_t ctrl;
    int err;
    if (e >= PEMU_ENGINES)
        return PEMU_EINVAL;
    ctrl = (uint16_t)(FIELD(pc, CTRL_START_PC) | FIELD((p->enabled >> e) & 1u, CTRL_ENABLE));
    if ((err = pemu_write1(p, ENG(e, PEMU_ENG_CTRL), ctrl)))
        return err;
    return pemu_write1(p, ENG(e, PEMU_ENG_CTRL), (uint16_t)(ctrl | FIELD(1u, CTRL_RESTART)));
}

int pemu_status(pemu_t *p, unsigned e, pemu_status_t *st)
{
    uint16_t v;
    int err;
    if (e >= PEMU_ENGINES)
        return PEMU_EINVAL;
    if ((err = pemu_read1(p, ENG(e, PEMU_ENG_STATUS), &v)))
        return err;
    st->tx = (uint8_t)GET(v, STATUS_TX_LEVEL);
    st->rx = (uint8_t)GET(v, STATUS_RX_LEVEL);
    st->f = (uint8_t)GET(v, STATUS_F);
    st->pc = (uint8_t)GET(v, STATUS_PC);
    return PEMU_OK;
}

int pemu_push(pemu_t *p, unsigned e, const uint32_t *v, size_t n)
{
    //any number of words in one frame, lo and hi in turn
    if (e >= PEMU_ENGINES)
        return PEMU_EINVAL;
    return frame(p, PEMU_CMD_FLIP, ENG(e, PEMU_ENG_TX_LO), 0, v, 0, 0, 2 * n);
}

int pemu_pop(pemu_t *p, unsigned e, uint32_t *v)
{
    pemu_status_t st;
    int err;
    if ((err = pemu_status(p, e, &st)))
        return err;
    if (!st.rx)
        return 0;
    if ((err = frame(p, PEMU_CMD_READ, ENG(e, PEMU_ENG_RX_LO), 0, 0, 0, v, 2)))
        return err;
    return 1;
}

int pemu_pop_all(pemu_t *p, unsigned e, uint32_t *v, size_t max)
{
    //every word waiting, in one frame
    pemu_status_t st;
    size_t n;
    int err;
    if ((err = pemu_status(p, e, &st)))
        return err;
    n = st.rx < max ? st.rx : max;
    if (n && (err = frame(p, PEMU_CMD_READ | PEMU_CMD_FLIP, ENG(e, PEMU_ENG_RX_LO), 0, 0, 0, v,
                          2 * n)))
        return err;
    return (int)n;
}

//triple modular redundancy: one program on all three engines, the pins
//that reach a pad voted 2 of 3

int pemu_tmr_mode(pemu_t *p, int on)
{
    uint16_t v = (uint16_t)(((on ? 1u : 0u) << PEMU_TMR_MODE_BIT) |
                            (p->fpin ? (1u << PEMU_TMR_FAULT_PIN_BIT) : 0u));
    return pemu_write1(p, PEMU_TMR, v);
}

int pemu_program_tmr(pemu_t *p, const uint16_t *words, size_t n, unsigned pc, const pemu_cfg_t *c)
{
    //tmr on, the program into all three banks, the configuration once (in
    //tmr mode it reaches all three), then all three started
    unsigned e;
    int err;
    if (n > 2 * PEMU_BANK_WORDS)
        return PEMU_EINVAL;
    if ((err = pemu_stop(p, ALL)) || (err = pemu_tmr_mode(p, 1)) ||
        (err = pemu_program(p, 0, words, n, c)))
        return err;
    for (e = 1; e < PEMU_ENGINES; e++)
        if ((err = pemu_write(p, (uint16_t)(PEMU_PROG + PEMU_BANK_STRIDE * e), words,
                              n < PEMU_BANK_WORDS ? n : PEMU_BANK_WORDS, 0)))
            return err;
    return pemu_resync(p, pc, 1);
}

int pemu_resync(pemu_t *p, unsigned pc, int run)
{
    //all three restart on one clock at pc with empty fifos, fault cleared
    p->enabled = run ? ALL : 0;
    return pemu_write1(p, PEMU_RESYNC, (uint16_t)((pc << PEMU_RESYNC_PC_SHIFT) |
                                                  ((run ? 1u : 0u) << PEMU_RESYNC_RUN_BIT)));
}

int pemu_tmr_status(pemu_t *p, pemu_tmr_t *t)
{
    uint16_t w[3];
    int err;
    if ((err = pemu_read(p, PEMU_TMR, w, 3, 0)))
        return err;
    t->fault = (uint8_t)GET(w[0], TMR_FAULT);
    t->open = (uint8_t)((w[0] >> PEMU_TMR_OPEN_BIT) & 1u);
    t->fault_pin = (uint8_t)((w[0] >> PEMU_TMR_FAULT_PIN_BIT) & 1u);
    t->seu = w[PEMU_SEU - PEMU_TMR];
    return PEMU_OK;
}

int pemu_upsets(pemu_t *p, uint16_t *seu)
{
    return pemu_read1(p, PEMU_SEU, seu);
}

int pemu_fault_pin(pemu_t *p, int on)
{
    uint16_t st;
    int err;
    p->fpin = on ? 1u : 0u;
    if ((err = pemu_read1(p, PEMU_TMR, &st)))
        return err;
    return pemu_write1(p, PEMU_TMR,
                       (uint16_t)((st & (1u << PEMU_TMR_MODE_BIT)) |
                                  (on ? (1u << PEMU_TMR_FAULT_PIN_BIT) : 0u)));
}

int pemu_inject_fault(pemu_t *p, unsigned copy)
{
    //bist: flip pin 4 of copy 0..2 while keeping tmr and fault_pin as set
    uint16_t st;
    int err;
    if (copy >= PEMU_ENGINES)
        return PEMU_EINVAL;
    if ((err = pemu_read1(p, PEMU_TMR, &st)))
        return err;
    st = (uint16_t)(st & ((1u << PEMU_TMR_MODE_BIT) | (1u << PEMU_TMR_FAULT_PIN_BIT)));
    return pemu_write1(p, PEMU_TMR, (uint16_t)(st | FIELD(copy + 1u, TMR_FAULT_INJ)));
}

int pemu_pins(pemu_t *p, uint32_t out, uint32_t dirs, uint32_t od)
{
    uint16_t w[6];
    w[0] = (uint16_t)out;
    w[1] = (uint16_t)(out >> 16);
    w[2] = (uint16_t)dirs;
    w[3] = (uint16_t)(dirs >> 16);
    w[4] = (uint16_t)od;
    w[5] = (uint16_t)(od >> 16);
    return pemu_write(p, PEMU_PIN_OUT, w, 6, 0);
}

int pemu_pin19(pemu_t *p, unsigned pin_a, unsigned pin_b, int mode_and)
{
    uint16_t v = (uint16_t)(((pin_a & PEMU_PIN19_MASK) << PEMU_PIN19_A_SHIFT) |
                            ((pin_b & PEMU_PIN19_MASK) << PEMU_PIN19_B_SHIFT) |
                            ((mode_and ? 1u : 0u) << PEMU_PIN19_AND_BIT));
    return pemu_write1(p, PEMU_PIN_XOR, v);
}

//sigma-delta vcxo dac on uo[7]

int pemu_dac_set(pemu_t *p, uint16_t val)
{
    return pemu_write1(p, PEMU_DAC_VAL, val);
}

int pemu_dac_ctrl(pemu_t *p, int en, int auto_mode)
{
    uint16_t v = (uint16_t)(((en ? 1u : 0u) << PEMU_DAC_EN_BIT) |
                            ((auto_mode ? 1u : 0u) << PEMU_DAC_AUTO_BIT));
    return pemu_write1(p, PEMU_DAC_CTRL, v);
}

//hardware debugger

int pemu_step(pemu_t *p, uint8_t mask)
{
    return pemu_write1(p, PEMU_DBG_STEP, (uint16_t)(mask & ALL));
}

int pemu_bp_hits(pemu_t *p, uint8_t *hits)
{
    uint16_t v;
    int err;
    if ((err = pemu_read1(p, PEMU_DBG_STEP, &v)))
        return err;
    *hits = (uint8_t)(v & ALL);
    return PEMU_OK;
}

int pemu_breakpoint(pemu_t *p, unsigned eng, unsigned pc, int en)
{
    uint16_t v;
    if (eng >= PEMU_ENGINES)
        return PEMU_EINVAL;
    v = (uint16_t)(((pc & PEMU_BP_PC_MASK) << PEMU_BP_PC_SHIFT) |
                   ((en ? 1u : 0u) << PEMU_BP_EN_BIT));
    return pemu_write1(p, ENG(eng, PEMU_ENG_BP), v);
}

//time unit

int pemu_tdc_pins(pemu_t *p, unsigned pin1, unsigned pin2)
{
    return pemu_write1(p, TU(PEMU_TU_PINS),
                       (uint16_t)((pin1 << PEMU_TU_PIN1_SHIFT) | (pin2 << PEMU_TU_PIN2_SHIFT)));
}

int pemu_tdc_interleave(pemu_t *p, int on)
{
    //mask bit 15 so a read-modify-write never toggles the test pulse
    uint16_t ctrl;
    int err;
    if ((err = pemu_read1(p, TU(PEMU_TU_DTC), &ctrl)))
        return err;
    ctrl = (uint16_t)(ctrl & ~(1u << PEMU_TU_PULSE_BIT));
    if (on)
        ctrl = (uint16_t)(ctrl | (1u << PEMU_TU_TDC_INTERLEAVE_BIT));
    else
        ctrl = (uint16_t)(ctrl & ~(1u << PEMU_TU_TDC_INTERLEAVE_BIT));
    return pemu_write1(p, TU(PEMU_TU_DTC), ctrl);
}

int pemu_tdc_bg_cal(pemu_t *p, int on)
{
    //route ch2 to the ring with bg_cal set, masking bit 15 on 0x802f
    uint16_t sel, ctrl;
    int err;
    if ((err = pemu_read1(p, TU(PEMU_TU_PINS), &sel)))
        return err;
    sel = (uint16_t)((sel & 0x1fu) |
                     ((on ? (unsigned)PEMU_TU_SRC_RING : 0u) << PEMU_TU_PIN2_SHIFT));
    if ((err = pemu_write1(p, TU(PEMU_TU_PINS), sel)))
        return err;
    if ((err = pemu_read1(p, TU(PEMU_TU_DTC), &ctrl)))
        return err;
    ctrl = (uint16_t)(ctrl & ~(1u << PEMU_TU_PULSE_BIT));
    if (on)
        ctrl = (uint16_t)((ctrl & ~(1u << PEMU_TU_TDC_INTERLEAVE_BIT)) |
                          (1u << PEMU_TU_BG_CAL_BIT));
    else
        ctrl = (uint16_t)(ctrl & ~(1u << PEMU_TU_BG_CAL_BIT));
    return pemu_write1(p, TU(PEMU_TU_DTC), ctrl);
}

int pemu_ring_run(pemu_t *p, int on)
{
    //mask bit 15 so a read-modify-write never toggles the test pulse
    uint16_t ctrl;
    int err;
    if ((err = pemu_read1(p, TU(PEMU_TU_DTC), &ctrl)))
        return err;
    ctrl = (uint16_t)(ctrl & ~((1u << PEMU_TU_PULSE_BIT) | (1u << PEMU_TU_RING_RUN_BIT)));
    if (on)
        ctrl = (uint16_t)(ctrl | (1u << PEMU_TU_RING_RUN_BIT));
    return pemu_write1(p, TU(PEMU_TU_DTC), ctrl);
}

int pemu_ring_count(pemu_t *p, uint16_t *cnt)
{
    uint16_t v;
    int err;
    if ((err = pemu_read1(p, PEMU_RING_CNT, &v)))
        return err;
    *cnt = (uint16_t)(v & PEMU_RING_CNT_MASK);
    return PEMU_OK;
}

int pemu_taps(pemu_t *p, uint16_t *cal)
{
    return pemu_read1(p, TU(PEMU_TU_CAL), cal);
}

int pemu_recip(pemu_t *p, uint16_t *recip)
{
    return pemu_read1(p, TU(PEMU_TU_RECIP), recip);
}

int pemu_calibrate(pemu_t *p, void (*wait)(void *), void *user, unsigned pin1, unsigned pin2,
                   uint16_t *taps)
{
    //the ring on channel 1 for a few windows, then the channels back
    int err;
    if ((err = pemu_tdc_pins(p, PEMU_TU_SRC_RING, pin2)))
        return err;
    wait(user);
    if ((err = pemu_taps(p, taps)))
        return err;
    return pemu_tdc_pins(p, pin1, pin2);
}

int pemu_last_stamp(pemu_t *p, unsigned ch, pemu_stamp_t *s)
{
    uint16_t w[4];
    int err;
    if (ch >= PEMU_TDC_CHANNELS)
        return PEMU_EINVAL;
    if ((err = pemu_read(p, TU_CH(ch, PEMU_TU_STAMP_LO), w, 4, 0)))
        return err;
    s->stamp = ((uint32_t)w[PEMU_TU_STAMP_HI] << 16) | w[PEMU_TU_STAMP_LO];
    s->rise = (uint8_t)((w[PEMU_TU_CODE] >> PEMU_TU_RISE_BIT) & 1u);
    s->hits = w[PEMU_TU_HITS];
    return PEMU_OK;
}

//a channel's code and hit count, polled until the count moves from last
static int next_hit(pemu_t *p, unsigned ch, uint16_t last, uint16_t *cr)
{
    uint32_t tries = 0;
    for (;;) {
        uint16_t w[2];
        int err = pemu_read(p, TU_CH(ch, PEMU_TU_CODE), w, 2, 0);
        if (err)
            return err;
        if (w[1] != last) {
            cr[0] = w[0];
            cr[1] = w[1];
            return PEMU_OK;
        }
        if (p->poll_max && ++tries >= p->poll_max)
            return PEMU_ETIMEOUT;
    }
}

int pemu_tdc_collect(pemu_t *p, unsigned ch, size_t n, uint8_t *rise, size_t *nrise,
                     uint8_t *fall, size_t *nfall)
{
    //a code is taken when the hit count moved; one now and then twice does
    //no harm as ring codes are random
    uint16_t last, cr[2];
    int err;
    if (ch >= PEMU_TDC_CHANNELS)
        return PEMU_EINVAL;
    *nrise = *nfall = 0;
    if ((err = pemu_read1(p, TU_CH(ch, PEMU_TU_HITS), &last)))
        return err;
    while (*nrise + *nfall < n) {
        if ((err = next_hit(p, ch, last, cr)))
            return err;
        if ((cr[0] >> PEMU_TU_RISE_BIT) & 1u)
            rise[(*nrise)++] = (uint8_t)(cr[0] & PEMU_TU_CODE_MASK);
        else
            fall[(*nfall)++] = (uint8_t)(cr[0] & PEMU_TU_CODE_MASK);
        last = cr[1];
    }
    return PEMU_OK;
}

int pemu_ring_codes(pemu_t *p, size_t n, uint8_t *rise, size_t *nrise, uint8_t *fall,
                    size_t *nfall, unsigned pin1, unsigned pin2)
{
    int err;
    if ((err = pemu_tdc_pins(p, PEMU_TU_SRC_RING, pin2)) ||
        (err = pemu_tdc_collect(p, 1, n, rise, nrise, fall, nfall)))
        return err;
    return pemu_tdc_pins(p, pin1, pin2);
}

//dtc, all in fs

static int32_t pmod(int64_t x, int32_t m)
{
    int64_t r = x % m;
    return (int32_t)(r < 0 ? r + m : r);
}

int pemu_dtc_write(pemu_t *p, unsigned code)
{
    return pemu_write1(p, TU(PEMU_TU_DTC), (uint16_t)(code & PEMU_TU_DTC_CODE_MASK));
}

int32_t pemu_period_fs(uint32_t clock_hz)
{
    return clock_hz ? (int32_t)rdiv(1000000000000000LL, clock_hz) : 0;
}

int32_t pemu_linear_fs(uint32_t clock_hz, uint16_t cal, unsigned code)
{
    //fs before the sample for a code, every tap the same: (code + 1/2) taps
    if (!clock_hz || !cal)
        return 0;
    return (int32_t)rdiv((int64_t)(2 * code + 1) * 1000000000000000LL,
                         2 * (int64_t)cal * clock_hz);
}

int32_t pemu_circ_mean(const int32_t *xs, size_t n, int32_t period)
{
    //a mean of times modulo a clock, unwrapped around the first
    int64_t s = 0;
    int32_t half = period / 2;
    size_t i;
    if (!n)
        return 0;
    for (i = 0; i < n; i++)
        s += pmod((int64_t)xs[i] - xs[0] + half, period) - half;
    return pmod(xs[0] + rdiv(s, (int64_t)n), period);
}

static int32_t code_fs(pemu_t *p, pemu_ps_fn ps, void *user, uint16_t cal, unsigned ch, uint16_t cr)
{
    unsigned code = cr & PEMU_TU_CODE_MASK, rise = (cr >> PEMU_TU_RISE_BIT) & 1u;
    return ps ? ps(user, ch, code, rise) : pemu_linear_fs(p->clock_hz, cal, code);
}

int pemu_dtc_burst(pemu_t *p, unsigned code, size_t n, pemu_ps_fn ps, void *user, int32_t *out)
{
    //n edges with a code, each from the host flipping pin 4, timed on
    //channel 1 through the loop back
    int32_t period = pemu_period_fs(p->clock_hz);
    uint16_t cal = 0, lvl, last, cr[2];
    size_t i;
    int err;
    if (!ps && (err = pemu_taps(p, &cal)))
        return err;
    if ((err = pemu_dtc_write(p, code)) || (err = pemu_read1(p, PEMU_PIN_OUT, &lvl)))
        return err;
    lvl = (lvl >> PEMU_DTC_PIN) & 1u;
    for (i = 0; i < n; i++) {
        if ((err = pemu_read1(p, TU_CH(1, PEMU_TU_HITS), &last)))
            return err;
        lvl ^= 1u;
        if ((err = pemu_write1(p, PEMU_PIN_OUT, (uint16_t)(lvl << PEMU_DTC_PIN))) ||
            (err = next_hit(p, 1, last, cr)))
            return err;
        out[i] = pmod((int64_t)period - code_fs(p, ps, user, cal, 1, cr[0]), period);
    }
    return PEMU_OK;
}

void pemu_dtc_weights(pemu_dtc_t *cal, int32_t base, const int32_t means[PEMU_DTC_BITS])
{
    //each stage less code 0, unwrapped to the clock nearest twice the one
    //below; cal->period set beforehand
    unsigned k;
    cal->base = base;
    for (k = 0; k < PEMU_DTC_BITS; k++) {
        int64_t d = pmod((int64_t)means[k] - base, cal->period);
        if (k)
            d += rdiv(2 * (int64_t)cal->w[k - 1] - d, cal->period) * cal->period;
        cal->w[k] = (int32_t)d;
    }
}

int pemu_dtc_measure(pemu_t *p, size_t n, pemu_ps_fn ps, void *user, unsigned pin2,
                     pemu_dtc_t *cal)
{
    //the nine bursts, code 0 and each bit, with channel 1 on the loop back
    int32_t got[64], base, means[PEMU_DTC_BITS];
    unsigned k;
    int err;
    if (!n || n > 64)
        return PEMU_EINVAL;
    cal->period = pemu_period_fs(p->clock_hz);
    if ((err = pemu_tdc_pins(p, PEMU_TU_SRC_LOOP, pin2)) ||
        (err = pemu_dtc_burst(p, 0, n, ps, user, got)))
        return err;
    base = pemu_circ_mean(got, n, cal->period);
    for (k = 0; k < PEMU_DTC_BITS; k++) {
        if ((err = pemu_dtc_burst(p, 1u << k, n, ps, user, got)))
            return err;
        means[k] = pemu_circ_mean(got, n, cal->period);
    }
    pemu_dtc_weights(cal, base, means);
    return pemu_dtc_write(p, 0);
}

int32_t pemu_dtc_delay(const pemu_dtc_t *cal, unsigned code)
{
    //fs over code 0
    int32_t s = 0;
    unsigned k;
    for (k = 0; k < PEMU_DTC_BITS; k++)
        if ((code >> k) & 1u)
            s += cal->w[k];
    return s;
}

unsigned pemu_dtc_units(const pemu_dtc_t *cal)
{
    //every code's mean unit into a clock, 1 to 255
    int64_t sum = pemu_dtc_delay(cal, PEMU_TU_DTC_CODE_MASK), u;
    if (sum <= 0)
        return 255;
    u = rdiv((int64_t)cal->period * PEMU_TU_DTC_CODE_MASK, sum);
    return u < 1 ? 1u : u > 255 ? 255u : (unsigned)u;
}

int pemu_dtc_auto(pemu_t *p, unsigned units, unsigned ch0)
{
    int err;
    if ((err = pemu_write1(p, TU(PEMU_TU_DTC_CAL), (uint16_t)(units & PEMU_TU_DTC_CAL_MASK))))
        return err;
    return pemu_write1(p, TU(PEMU_TU_DTC), (uint16_t)((1u << PEMU_TU_DTC_AUTO_BIT) |
                                                       ((ch0 & 3u) << PEMU_TU_CH0_SHIFT)));
}

unsigned pemu_dtc_best(const pemu_dtc_t *cal, int32_t want)
{
    //the code nearest want fs over code 0, the lowest of a tie
    unsigned c, best = 0;
    int64_t err = -1;
    for (c = 0; c <= PEMU_TU_DTC_CODE_MASK; c++) {
        int64_t e = (int64_t)pemu_dtc_delay(cal, c) - want;
        if (e < 0)
            e = -e;
        if (err < 0 || e < err) {
            err = e;
            best = c;
        }
    }
    return best;
}

int pemu_dtc_skew(pemu_t *p, size_t n, pemu_ps_fn ps, void *user, int32_t skew[3])
{
    //the test pulse leaves a flop on a clock edge into all three channels
    //at once; raw codes reach past where stamps saturate
    const uint16_t pulse = (uint16_t)(PEMU_TU_CH0_PULSE << PEMU_TU_CH0_SHIFT);
    int64_t sums[PEMU_TDC_CHANNELS] = {0};
    uint16_t cal = 0, last[PEMU_TDC_CHANNELS], cr[2];
    int32_t t[PEMU_TDC_CHANNELS];
    size_t i;
    unsigned k;
    int err;
    if (!n)
        return PEMU_EINVAL;
    if (!ps && (err = pemu_taps(p, &cal)))
        return err;
    if ((err = pemu_tdc_pins(p, PEMU_TU_SRC_PULSE, PEMU_TU_SRC_PULSE)) ||
        (err = pemu_write1(p, TU(PEMU_TU_DTC), pulse)))
        return err;
    for (i = 0; i < n; i++) {
        for (k = 0; k < PEMU_TDC_CHANNELS; k++)
            if ((err = pemu_read1(p, TU_CH(k, PEMU_TU_HITS), &last[k])))
                return err;
        if ((err = pemu_write1(p, TU(PEMU_TU_DTC), (uint16_t)(pulse | (1u << PEMU_TU_PULSE_BIT)))))
            return err;
        for (k = 0; k < PEMU_TDC_CHANNELS; k++) {
            if ((err = next_hit(p, k, last[k], cr)))
                return err;
            t[k] = code_fs(p, ps, user, cal, k, cr[0]);
        }
        for (k = 0; k < PEMU_TDC_CHANNELS; k++)
            sums[k] += (int64_t)t[0] - t[k];
    }
    for (k = 0; k < PEMU_TDC_CHANNELS; k++)
        skew[k] = (int32_t)rdiv(sums[k], (int64_t)n);
    return pemu_dtc_write(p, 0);
}

//mil-std-1553b remote terminal words

unsigned pemu_m1553_parity(uint16_t word)
{
    //odd parity over the 16 bits
    unsigned ones = 0;
    while (word) {
        ones += word & 1u;
        word >>= 1;
    }
    return 1u - ones % 2u;
}

uint32_t pemu_m1553_status(unsigned rt, unsigned bits, unsigned gap)
{
    //gap in half bits, the status sync, the rt address on top of the status
    //bits, its parity
    uint16_t word = (uint16_t)(((rt & 31u) << 11) | (bits & 0x7ffu));
    return ((uint32_t)gap << 18) | (1ul << 17) | ((uint32_t)word << 1) | pemu_m1553_parity(word);
}

uint32_t pemu_m1553_data(uint16_t word)
{
    //a transmit data word, data sync
    return ((uint32_t)word << 1) | pemu_m1553_parity(word);
}

unsigned pemu_m1553_rt_define(unsigned rt)
{
    //m1553_rt's rt define, the command sync over the address
    return 32u + (rt & 31u);
}

//spacewire rmap

uint8_t pemu_rmap_crc8(const uint8_t *d, size_t n, uint8_t crc)
{
    //x^8 + x^2 + x + 1, each byte lsb first as spacewire sends it, so the
    //polynomial reflected and shifted right
    size_t i;
    unsigned b;
    for (i = 0; i < n; i++) {
        crc ^= d[i];
        for (b = 0; b < 8; b++)
            crc = (uint8_t)((crc >> 1) ^ ((crc & 1u) ? 0xe0u : 0u));
    }
    return crc;
}
