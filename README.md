# UART

## Documentation

For full documentation and usage, visit **<https://charriertim.github.io/uart/>**.

## Summary

FPGA project for the Zedboard centered on a UART peripheral and an AXI-Lite register block to
control IPs/peripherals (SPI, VGA, etc.)

Control & status register (CSR) automation is done with [SystemRDL](https://github.com/systemrdl)
and [PeakRDL-regblock-vhdl](https://peakrdl-regblock-vhdl.readthedocs.io/).

Most of the design is built from scratch, but some IPs are taken from the
[Open Logic FPGA Standard Library](https://github.com/open-logic/open-logic).

![UART top-level FPGA architecture](hw/doc/assets/uart-TOP-FPGA.svg)

The verification environment used is [VUnit framework](https://github.com/VUnit/vunit).

The FPGA can be simulated with code coverage using [NVC](https://github.com/nickg/nvc),
[GHDL](https://github.com/ghdl/ghdl), [JanusHDL](https://que.no/janushdl/), or
ModelSim/QuestaSim.

Synthesis and implementation are done with Vivado.
