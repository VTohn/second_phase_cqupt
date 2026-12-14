#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/ysqy_project.srcs/sources_1/new"
TB="$ROOT/ysqy_project.srcs/sim_1/new/mem_data_tb.sv"
VIVADO_BIN="${VIVADO_BIN:-/home/vtohn/Xilinx/Vivado/2023.2/bin}"
RUN_DIR="$(mktemp -d "${TMPDIR:-/tmp}/ysqy-mem-data-tb.XXXXXX")"
trap 'rm -rf "$RUN_DIR"' EXIT

"$VIVADO_BIN/xvlog" -sv -i "$SRC" \
    -i "$(dirname "$TB")" \
    "$SRC/my_package.sv" \
    "$SRC/decoder.sv" \
    "$SRC/alu.sv" \
    "$SRC/align_checker.sv" \
    "$SRC/mem_data.sv" \
    "$TB"
"$VIVADO_BIN/xelab" --timescale 1ns/1ps work.mem_data_tb -s mem_data_tb_sim
"$VIVADO_BIN/xsim" mem_data_tb_sim -R
