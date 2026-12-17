# Shared Design Verification

This directory holds verification assets reused by multiple blocks and the FPGA top-level:

* `common/`: shared VHDL testbench packages
* `models/`: behavioral UART, SPI, and PLL models
* `vunit/`: shared Python setup for VUnit and simulator support

Keep block-specific testbenches and their `coverage.spec` files in `hw/ip/<block>/dv`; keep
top-level tests in `hw/top_fpga/dv`.

See the [FPGA integration testbench reference](doc/tb_top_fpga.md) and
[testcase descriptions](doc/testcases_top_fpga.md) for the system-level checks.
