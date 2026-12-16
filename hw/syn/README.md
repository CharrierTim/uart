# Synthesis Folder

This directory contains constraints, synthesis scripts, and results for the FPGA implementation of the design.
Only uses the Vivado toolchain.

| Path          | Purpose                                                       |
| ------------- | ------------------------------------------------------------- |
| `constraints` | The pinout and timing constraints for the FPGA implementation |
| `results`     | Synthesis results for the FPGA implementation                 |
| `scripts`     | Synthesis scripts for the FPGA implementation                 |

To run synthesis, use the following command:

``` bash
vivado -mode batch -nojournal -source hw/syn/scripts/run_synthesis.tcl
```
