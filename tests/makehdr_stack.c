/*
 * makehdr_stack.c: mMakeHdr must not read its coordinate system from
 * leftover stack memory.
 *
 * mMakeHdr reads the input table's coordinate system and equinox from
 * header keywords into local buffers. When a table had none of those
 * keywords (an mImgtbl table with corners, as MontagePy makes by default),
 * the buffers were never set, so
 * the system was parsed from whatever an earlier call had left on the
 * stack. Text starting "ga" made the equatorial input galactic, "ec" made
 * it ecliptic, and so on. A fresh process usually has zeroed stack, but
 * repeated MontagePy calls in one process gave different headers.
 *
 * This test fills the stack with "gagaga..." (and "agagag...", so either
 * alignment of the buffer starts with "ga"), then makes a header from a
 * two-image equatorial corner table and checks the centre is still (10.015, 20).
 *
 * Usage: makehdr_stack <table> <output header>
 * Exit status 0 on success, 1 on failure.
 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#include <montage.h>

#define JUNK (256 * 1024)

/* Fill a large stack frame with a two-letter pattern. noinline and the
   volatile array keep the compiler from dropping the writes. */
static void __attribute__((noinline)) fill_stack(char a, char b)
{
    volatile char junk[JUNK];
    size_t        i;

    for (i = 0; i < JUNK; i++)
        junk[i] = (i % 2) ? b : a;
}

static int make(const char *label, char *table, char *out)
{
    struct mMakeHdrReturn *r;
    int                    ok;

    r = mMakeHdr(table, out, "EquJ", 2000., 0., 0, 0., 0, 0, 0);
    if (r == NULL) {
        fprintf(stderr, "FAIL: %s: mMakeHdr returned NULL\n", label);
        return 0;
    }
    ok = r->status == 0
      && fabs(r->clon - 10.015) < 1e-6
      && fabs(r->clat - 20.0)   < 1e-6;
    if (ok)
        printf("ok   %s: centre (%.6f, %.6f)\n", label, r->clon, r->clat);
    else
        fprintf(stderr, "FAIL: %s: status %d, centre (%.6f, %.6f), expected "
                "(10.015, 20): %s\n", label, r->status, r->clon, r->clat, r->msg);
    free(r);
    return ok;
}

int main(int argc, char **argv)
{
    int ok = 1;

    if (argc != 3) {
        fprintf(stderr, "usage: %s <table> <output header>\n", argv[0]);
        return 1;
    }
    ok &= make("clean stack", argv[1], argv[2]);
    fill_stack('g', 'a');
    ok &= make("stack filled with \"gaga...\"", argv[1], argv[2]);
    fill_stack('a', 'g');
    ok &= make("stack filled with \"agag...\"", argv[1], argv[2]);
    return ok ? 0 : 1;
}
