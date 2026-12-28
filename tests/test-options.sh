#!/bin/sh
# Exercise only command-line parsing; --version ensures daemon startup is never reached.
set -eu
cd "$(dirname "$0")/.."
check_bad() {
    if ./src/swapspace "$1" --version >/dev/null 2>&1; then
        echo "Incorrectly accepted: $1" >&2
        exit 1
    fi
}
check_bad --cooldown=k
check_bad --cooldown=999999999999999999999999999999
check_bad --max_swapsize=9000000000000000000t
check_bad --max_swapsize=9000000000000000000k
check_bad --max_swapsize=-9000000000000000000k
check_bad --max_swapsize=4mfoo
check_bad "--configfile=$(printf '%4096s' '' | tr ' ' x)"
./src/swapspace --max_swapsize=4m --cooldown=0 --version >/dev/null
echo "Option parser tests passed"
