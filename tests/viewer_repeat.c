/*
 * viewer_repeat.c: repeated mViewer calls in one process must not crash.
 *
 * mViewer keeps its image and overlay buffers in file-scope pointers.
 * mViewer_memCleanup() freed them without resetting them, so after one
 * successful call any later call that returned early through the cleanup
 * (for example "NAXIS1 is zero." on an HDU without data) freed the same
 * memory again and glibc aborted the process. Separately, asking for a
 * table HDU passed a NULL WCS header to wcsinit() and segfaulted.
 * MontagePy users hit both, because every call runs in the same process.
 *
 * The test writes three files in the current directory:
 *   image.fits          a 64x64 image in the primary HDU
 *   empty_primary.fits  NAXIS = 0 primary, 64x64 image in HDU 1
 *   table.fits          64x64 image in the primary HDU, an ASCII table in HDU 1
 * Each case runs in a child process, so a crash is reported as a failure
 * instead of ending the test.
 *
 * Exit status 0 on success, 1 on failure, 2 if the files can't be written.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

#include <fitsio.h>
#include <montage.h>

#define N 64

static int write_image(fitsfile *f, int *status)
{
    long   naxes[2] = {N, N};
    float  pix[N * N];
    int    i;

    for (i = 0; i < N * N; i++)
        pix[i] = (float)(i % N + i / N);
    fits_create_img(f, FLOAT_IMG, 2, naxes, status);
    fits_write_img(f, TFLOAT, 1, N * N, pix, status);
    return *status;
}

static int make_files(void)
{
    fitsfile *f;
    int       status = 0;
    char     *ttype[] = {"NAME"}, *tform[] = {"A8"}, *row[] = {"star"};

    fits_create_file(&f, "!image.fits", &status);
    write_image(f, &status);
    fits_close_file(f, &status);

    fits_create_file(&f, "!empty_primary.fits", &status);
    fits_create_img(f, FLOAT_IMG, 0, NULL, &status);
    write_image(f, &status);
    fits_close_file(f, &status);

    fits_create_file(&f, "!table.fits", &status);
    write_image(f, &status);
    fits_create_tbl(f, ASCII_TBL, 1, 1, ttype, tform, NULL, "OBJECTS", &status);
    fits_write_col(f, TSTRING, 1, 1, 1, 1, row, &status);
    fits_close_file(f, &status);

    if (status)
        fits_report_error(stderr, status);
    return status;
}

static int view(const char *file, int hdu, const char *want)
{
    struct mViewerReturn *r;  /* mViewer's own static struct: not freed */
    char                  cmd[256];
    int                   ok;

    snprintf(cmd, sizeof cmd, "-nowcs -ct 0 -gray %s[%d] -1s max gaussian-log", file, hdu);
    r = mViewer(cmd, "viewer_repeat.png", 2, "png", "", 0);  /* 2: command string */
    if (r == NULL)
        return 0;
    ok = want == NULL ? r->status == 0
                      : r->status == 1 && strstr(r->msg, want) != NULL;
    if (!ok)
        fprintf(stderr, "     %s[%d]: status %d: %s\n", file, hdu, r->status, r->msg);
    return ok;
}

/* A good image, then the case under test, then the good image again,
   all in one child process. */
static int run(const char *label, const char *bad, int badhdu, const char *want)
{
    pid_t pid;
    int   st;

    fflush(NULL);
    if ((pid = fork()) == 0)
        _exit(view("image.fits", 0, NULL) && view(bad, badhdu, want)
              && view("image.fits", 0, NULL) ? 0 : 1);
    if (pid < 0 || waitpid(pid, &st, 0) != pid) {
        fprintf(stderr, "FAIL: %s: cannot run the case\n", label);
        return 0;
    }
    if (WIFEXITED(st) && WEXITSTATUS(st) == 0) {
        printf("ok   %s\n", label);
        return 1;
    }
    if (WIFSIGNALED(st))
        fprintf(stderr, "FAIL: %s: killed by signal %d\n", label, WTERMSIG(st));
    else
        fprintf(stderr, "FAIL: %s: unexpected mViewer result\n", label);
    return 0;
}

int main(void)
{
    int ok = 1;

    if (make_files())
        return 2;
    ok &= run("an empty primary HDU after a good call returns an error",
              "empty_primary.fits", 0, "NAXIS1 is zero");
    ok &= run("an image extension after a good call renders",
              "empty_primary.fits", 1, NULL);
    ok &= run("a table HDU is rejected as not an image",
              "table.fits", 1, "not an image");
    return ok ? 0 : 1;
}
