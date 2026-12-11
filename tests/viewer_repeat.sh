#!/bin/sh
# Repeated mViewer calls in one process (as MontagePy makes them) must not
# crash on an HDU without data or on a table HDU. See tests/viewer_repeat.c.
#
# Needs a completed bundled-CFITSIO `make` (links MontageLib/libmontage.a
# with the libraries in lib/).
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
for f in "$root/MontageLib/libmontage.a" "$root/lib/libcfitsio.a" \
         "$root/lib/freetype/lib/libfreetype.a"; do
    if [ ! -f "$f" ]; then
        echo "FAIL: $f missing; run make first" >&2
        exit 1
    fi
done

cc=${CC:-cc}
tmp=$(mktemp -d "${TMPDIR:-/tmp}/montage-viewer.XXXXXXXX") || exit 1
trap 'rm -rf "$tmp"' 0
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 131' QUIT

$cc -g -I"$root/MontageLib" -I"$root/lib/include" \
    "$root/tests/viewer_repeat.c" "$root/MontageLib/libmontage.a" \
    -L"$root/lib" -lwcs -lcoord -lcfitsio -ljpeg -llodepng -lmtbl -ljson -lcmd \
    "$root/lib/freetype/lib/libfreetype.a" -lm \
    -o "$tmp/viewer_repeat"
if [ $? -ne 0 ]; then
    echo 'FAIL: cannot build the mViewer repeat test' >&2
    exit 1
fi

cd "$tmp" || exit 1
./viewer_repeat
