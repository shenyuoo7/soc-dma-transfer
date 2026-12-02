#!/bin/sh
set -eu
cd "$(dirname "$0")"
build=$(mktemp -d)
trap 'rm -f "$build/test.vvp"; rmdir "$build"' EXIT
iverilog -g2012 -s tb_idma_dual_frontend -o "$build/test.vvp" idma_dual_frontend.sv tb_idma_dual_frontend.sv
vvp "$build/test.vvp"
