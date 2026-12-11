#!/bin/sh
# Montage regression tests. Run with `make test` from the repository root.
# Each entry is a script in tests/. Exit status 0 is PASS; 77 means the test
# cannot run on this machine (e.g. the compiler lacks a needed feature) and
# is reported as SKIP, not as a failure; anything else is FAIL. Tests that
# run programs installed by `make` expect it to have completed.
set -u
# An exported CDPATH makes `cd` print the directory (and can pick another
# tree); unsetting it here also clears it for the tests run below.
unset CDPATH
cd "$(dirname "$0")/.." || exit 1
logs=$(mktemp -d) || exit 1
trap 'rm -rf "$logs"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 131' QUIT

pass=0
fail=0
skip=0
for t in \
    c23_default_build.sh \
    hpx_coord.sh \
    c23_headers.sh \
    cfitsio_bundled.sh \
    fits_pipeline.sh \
    uninit_buffers.sh \
    makehdr_stack.sh \
    viewer_repeat.sh \
    wheel_objects.sh \
    system_cfitsio.sh \
    system_cfitsio_pkgconfig.sh \
    system_provider.sh \
    system_cve_check.sh \
    mode_transition.sh \
    system_mode_targets.sh \
    json_val_short_layout.sh \
    configure_keeps_selection.sh \
    release_tarball.sh \
    wheel_staging_guard.sh \
    check_version.sh \
    check_macos_wheel.sh \
    standalone_subdir.sh \
    system_mode_build.sh \
    ; do
    printf '%-32s ' "$t"
    sh "tests/$t" > "$logs/$t.log" 2>&1
    status=$?
    if [ "$status" -eq 0 ]; then
        echo PASS
        pass=$((pass + 1))
    elif [ "$status" -eq 77 ]; then
        echo "SKIP  ($(tail -n 1 "$logs/$t.log" | sed 's/^SKIP: //'))"
        skip=$((skip + 1))
    else
        echo FAIL
        fail=$((fail + 1))
        tail -n 25 "$logs/$t.log" | sed 's/^/    /'
    fi
done
echo "Results: $pass passed, $fail failed, $skip skipped"
[ "$fail" -eq 0 ]
