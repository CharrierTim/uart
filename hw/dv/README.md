# Shared Design Verification

This directory holds verification assets reused by multiple blocks and the FPGA top-level:

- `common/`: shared VHDL testbench packages
- `models/`: behavioral UART, SPI, and PLL models
- `vunit/`: shared Python setup for VUnit and simulator support

Keep block-specific testbenches and their `coverage.spec` files in `hw/ip/<block>/dv`; keep top-level tests in `hw/top_fpga/dv`.
