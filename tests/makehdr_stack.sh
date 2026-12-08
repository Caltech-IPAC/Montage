#!/bin/sh
# mMakeHdr must give the same header whatever an earlier call left on the
# stack. See tests/makehdr_stack.c.
#
# Needs a completed bundled-CFITSIO `make` (links MontageLib/MakeHdr and
# MontageLib/util objects with the libraries in lib/).
set -u
unset CDPATH
root=$(cd "$(dirname "$0")/.." && pwd) || exit 1

skip() {
    echo "SKIP: $*"
    exit 77
}

if [ "$(sed -n 1p "$root/.cfitsio-build-mode" 2>/dev/null)" = 1 ]; then
    skip "needs a bundled CFITSIO build (this tree was built with USE_SYSTEM_CFITSIO=1)"
fi
obj=$root/MontageLib/MakeHdr/montageMakeHdr.o
util=$root/MontageLib/util
for f in "$obj" "$util/debugCheck.o" "$util/checkFile.o" "$util/checkHdr.o" \
         "$util/checkWCS.o" "$root/lib/libcfitsio.a"; do
    if [ ! -f "$f" ]; then
        echo "FAIL: $f missing; run make first" >&2
        exit 1
    fi
done

cc=${CC:-cc}
tmp=$(mktemp -d "${TMPDIR:-/tmp}/montage-makehdr.XXXXXXXX") || exit 1
trap 'rm -rf "$tmp"' 0
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 131' QUIT

# -O0 keeps the stack frames the test relies on.
$cc -O0 -g -I"$root/MontageLib" -I"$root/lib/include" \
    "$root/tests/makehdr_stack.c" "$obj" "$util/debugCheck.o" "$util/checkFile.o" \
    "$util/checkHdr.o" "$util/checkWCS.o" \
    -L"$root/lib" -lwcs -lboundaries -lmtbl -lcoord -lcfitsio -lm \
    -o "$tmp/makehdr_stack"
if [ $? -ne 0 ]; then
    echo 'FAIL: cannot build the mMakeHdr stack test' >&2
    exit 1
fi

# Two 50x50 TAN images 0.03 degrees apart in RA. mImgtbl -c adds the
# ra1..dec4 corner columns (MontagePy's mImgtbl does by default), so
# mMakeHdr uses the corners and the table's coordinate system, and the
# table header has no coordinate-system keywords.
bin=$root/bin
for p in mMakeImg mImgtbl; do
    if [ ! -x "$bin/$p" ]; then
        echo "FAIL: $bin/$p missing; run make first" >&2
        exit 1
    fi
done
mkdir "$tmp/raw"
for ra in 10.0 10.03; do
    cat > "$tmp/$ra.hdr" <<HDR
SIMPLE  =                    T
BITPIX  =                  -64
NAXIS   =                    2
NAXIS1  =                   50
NAXIS2  =                   50
CTYPE1  = 'RA---TAN'
CTYPE2  = 'DEC--TAN'
EQUINOX =               2000.0
CRVAL1  =               $ra
CRVAL2  =                 20.0
CRPIX1  =                 25.5
CRPIX2  =                 25.5
CDELT1  =               -0.001
CDELT2  =                0.001
END
HDR
    "$bin/mMakeImg" "$tmp/$ra.hdr" "$tmp/raw/$ra.fits" >/dev/null || {
        echo "FAIL: mMakeImg $ra" >&2; exit 1; }
done
"$bin/mImgtbl" -c "$tmp/raw" "$tmp/images.tbl" >/dev/null || {
    echo "FAIL: mImgtbl" >&2; exit 1; }

cd "$tmp" || exit 1
./makehdr_stack images.tbl out.hdr
