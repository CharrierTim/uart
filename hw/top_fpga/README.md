# FPGA Top Level

This directory contains the board-level top entity and its system-level verification.

* RTL: `rtl/top_fpga.vhd`
* VUnit testbench: `dv/tb/`, run with `uv run hw/top_fpga/dv/run.py --without_unisim`
* Synthesis and constraints: [`hw/syn`](../syn/)
* IP blocks: [`hw/ip`](../ip/) and [`hw/vendor`](../vendor/)
