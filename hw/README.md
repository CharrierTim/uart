# Hardware Folder

This directory contains first-party RTL, verification, and FPGA implementation assets.

| Path              | Purpose                                                              |
| ----------------- | -------------------------------------------------------------------- |
| `doc`             | Documentation for the hardware and FPGA design                       |
| `dv`              | Shared VUnit setup, common testbench packages, and simulation models |
| `ip/<block>/data` | Inputs such as the register-block SystemRDL description              |
| `ip/<block>/dv`   | Block-level VUnit runner, `coverage.spec`, and testbench             |
| `ip/<block>/rtl`  | RTL for an individual hardware block                                 |
| `syn`             | Vivado synthesis script, constraints, and results                    |
| `top_fpga`        | FPGA top-level RTL and system-level verification                     |
| `vendor`          | External IP and the Open-Logic submodule                             |
