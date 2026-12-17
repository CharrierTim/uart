# UART project

Documentation for the UART Project targeting the Zedboard device.

<div class="grid cards" markdown>

- **[IPs](modules.md)** <!-- rumdl-disable-line ul-style -->

    Explore the FPGA modules and their roles.

- **[Registers](../ip/regblock/doc/regblock.md)** <!-- rumdl-disable-line ul-style -->

    Find register addresses, fields, and descriptions.

- **[Setup and simulation](usage.md)** <!-- rumdl-disable-line ul-style -->

    Install the tools and run the testbench.

- **[Protocol](../ip/uart/doc/uart_axi_lite_bridge.md#protocol)** <!-- rumdl-disable-line ul-style -->

    Learn how UART commands read and write registers.

</div>

## Overview

FPGA project for the Zedboard centered on a UART peripheral and an AXI-Lite register block to
control IPs/peripherals (SPI, VGA, etc.)

Control & status register (CSR) automation is done with [SystemRDL](https://github.com/systemrdl)
and [PeakRDL-regblock-vhdl](https://peakrdl-regblock-vhdl.readthedocs.io/).

Most of the design is built from scratch, but some IPs are taken from the
[Open Logic FPGA Standard Library](https://github.com/open-logic/open-logic).

Verification uses the [`VUnit` framework](https://github.com/VUnit/vunit) with code coverage across
open-source, free and commercial simulators:

* [`nvc` simulator](https://github.com/nickg/nvc)
* [`GHDL` simulator](https://github.com/ghdl/ghdl)
* [JanusHDL simulator](https://que.no/janushdl/)
* `QuestaSim`/`ModelSim` simulator

Synthesis and implementation are done with Vivado.

## FPGA Overview

The FPGA design consists of the following main components:

<div data-drawio="cJXv286sOCk7fawuext4" aria-label="UART Top FPGA"></div>

[see how the FPGA modules connect](../top_fpga/doc/top_fpga.md)

## List of Abbreviations

| Abbreviation | Definition                                          |
| ------------ | --------------------------------------------------- |
| ASCII        | American Standard Code for Information Interchange  |
| CR           | Carriage Return                                     |
| CS           | Chip Select                                         |
| FIFO         | First In, First Out                                 |
| FPGA         | Field-Programmable Gate Array                       |
| FSM          | Finite State Machine                                |
| I/O          | Input/Output                                        |
| LF           | Line Feed                                           |
| LSB          | Least Significant Bit                               |
| LVCMOS       | Low Voltage Complementary Metal-Oxide-Semiconductor |
| MISO         | Master In Slave Out                                 |
| MOSI         | Master Out Slave In                                 |
| MSB          | Most Significant Bit                                |
| PLL          | Phase-Locked Loop                                   |
| RTL          | Register Transfer Level                             |
| RX           | Receive                                             |
| SCLK         | Serial Clock                                        |
| SPI          | Serial Peripheral Interface                         |
| TX           | Transmit                                            |
| UART         | Universal Asynchronous Receiver-Transmitter         |
| VGA          | Video Graphics Array                                |
| VHDL         | VHSIC Hardware Description Language                 |
| VHSIC        | Very High Speed Integrated Circuit                  |

## Tools Versions

| Tool                      | Version                                                 |
| ------------------------- | ------------------------------------------------------- |
| **NVC**                   | `nvc 1.23.1 (1.23.1.r0.gfab54a9e9) (Using LLVM 23.1.5)` |
| **Open-Logic**            | `4.8.0 (5136eedce163fb23fecb647d7a00fc6861e4d6d0)`      |
| **PeakRDL-regblock-vhdl** | `v1.3.1.1`                                              |
| **PeakRDL**               | `1.5.0`                                                 |
| **rumdl**                 | `0.4.2`                                                 |
| **rdlfmt**                | `0.3.0`                                                 |
| **Ruff**                  | `v0.17.7`                                               |
| **Vivado**                | `2025.2`                                                |
| **VSG**                   | `VHDL Style Guide (VSG) version: 3.36.0`                |
| **VUnit**                 | `5.0.0.dev17`                                           |

## Clocking Configuration

The FPGA uses a PLL (`clk_wiz_0`) to generate internal clocks from the input clock.

<table>
    <thead>
        <tr>
            <th>Signal Name</th>
            <th>Type</th>
            <th>Frequency</th>
            <th>Description</th>
        </tr>
    </thead>
    <tbody>
        <tr class="section-header">
            <td colspan="4"><strong>PLL Input</strong></td>
        </tr>
        <tr>
            <td><code>clk_in1</code></td>
            <td>Clock</td>
            <td>100 MHz</td>
            <td>Input clock from <code>PAD_I_CLK</code> (Y9)</td>
        </tr>
        <tr class="section-header">
            <td colspan="4"><strong>PLL Outputs</strong></td>
        </tr>
        <tr>
            <td><code>clk_out1</code></td>
            <td>Clock</td>
            <td>50 MHz</td>
            <td>Internal system clock (<code>internal_clk</code>)</td>
        </tr>
        <tr>
            <td><code>clk_out2</code></td>
            <td>Clock</td>
            <td>65 MHz</td>
            <td>VGA clock (<code>vga_clk</code>)</td>
        </tr>
        <tr>
            <td><code>locked</code></td>
            <td>Status</td>
            <td>-</td>
            <td>PLL lock indicator (<code>pll_locked</code>)</td>
        </tr>
    </tbody>
</table>

## Inputs and Outputs

The FPGA defines the following inputs/outputs:

| Pin Name             | Pin Number | Direction | Resistor | Slew | IOSTANDARD |
| -------------------- | ---------- | --------- | -------- | ---- | ---------- |
| `PAD_I_CLK`          | Y9         | in        | -        | -    | LVCMOS33   |
| `PAD_I_ARST_P`       | BTN6       | in        | -        | -    | LVCMOS18   |
| `PAD_I_UART_RX`      | Y11        | in        | PULL-UP  | -    | LVCMOS33   |
| `PAD_O_UART_TX`      | AA11       | out       | PULL-UP  | -    | LVCMOS33   |
| `PAD_O_SCLK`         | W12        | out       | -        | -    | LVCMOS33   |
| `PAD_O_MOSI`         | W11        | out       | -        | -    | LVCMOS33   |
| `PAD_I_MISO`         | W10        | in        | -        | -    | LVCMOS33   |
| `PAD_O_CS_N`         | W8         | out       | PULL-UP  | -    | LVCMOS33   |
| `PAD_I_SWITCH_0`     | F22        | in        | -        | -    | LVCMOS18   |
| `PAD_I_SWITCH_1`     | G22        | in        | -        | -    | LVCMOS18   |
| `PAD_I_SWITCH_2`     | H22        | in        | -        | -    | LVCMOS18   |
| `PAD_I_SWITCH_3`     | F21        | in        | -        | -    | LVCMOS18   |
| `PAD_I_SWITCH_4`     | H19        | in        | -        | -    | LVCMOS18   |
| `PAD_I_SWITCH_5`     | H18        | in        | -        | -    | LVCMOS18   |
| `PAD_I_SWITCH_6`     | H17        | in        | -        | -    | LVCMOS18   |
| `PAD_I_SWITCH_7`     | M15        | in        | -        | -    | LVCMOS18   |
| `PAD_O_LED_0`        | T22        | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_BLUE[0]`  | Y21        | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_BLUE[1]`  | Y20        | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_BLUE[2]`  | AB20       | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_BLUE[3]`  | AB19       | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_GREEN[0]` | AB22       | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_GREEN[1]` | AA22       | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_GREEN[2]` | AB21       | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_GREEN[3]` | AA21       | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_RED[0]`   | V20        | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_RED[1]`   | U20        | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_RED[2]`   | V19        | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_RED[3]`   | V18        | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_HSYNC`    | AA19       | out       | -        | -    | LVCMOS33   |
| `PAD_O_VGA_VSYNC`    | Y19        | out       | -        | -    | LVCMOS33   |

## Design architecture

* [FPGA modules and their roles](modules.md)

## Testbench

* [FPGA integration testbench](../dv/doc/tb_top_fpga.md)
* [FPGA integration testcases](../dv/doc/testcases_top_fpga.md)
