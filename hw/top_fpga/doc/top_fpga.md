# Top FPGA

VHDL Source:
[top_fpga.vhd](https://github.com/CharrierTim/uart/blob/main/hw/top_fpga/rtl/top_fpga.vhd)

## Description

Top-Level of the FPGA.

______________________________________________________________________

## Overview

The following figure depicts the Top-Level:

<div data-drawio="cJXv286sOCk7fawuext4" aria-label="UART Top FPGA"></div>

______________________________________________________________________

## Generics

<div class="generics-table" markdown="1">

| Generic Name   | Type         | Default Value | Description                                                                                       |
| -------------- | ------------ | ------------- | ------------------------------------------------------------------------------------------------- |
| `G_GIT_ID`     | vector[31:0] | 0x00000000    | Git identifier at bitstream generation time. Automatically set by the `run_synthesis.tcl` script. |
| `G_GIT_STATUS` | std_logic    | 0b0           | Git status at bitstream generation time. Automatically set by the `run_synthesis.tcl` script.     |
| `G_FPGA_ID`    | vector[31:0] | 0x00000000    | FPGA identification information. Set by the `run_synthesis.tcl` script.                           |

</div>

______________________________________________________________________

## Inputs and Outputs

<div class="ports-table" markdown="1">

| Port Name         | Type        | Direction | Default Value | Description                                                  |
| ----------------- | ----------- | :-------: | ------------- | ------------------------------------------------------------ |
| `PAD_I_CLK`       | std_logic   |    in     | -             | Input clock                                                  |
| `PAD_I_ARST_P`    | std_logic   |    in     | -             | Input asynchronous reset, active high                        |
| `PAD_I_UART_RX`   | std_logic   |    in     | -             | Input UART RX line                                           |
| `PAD_O_UART_TX`   | std_logic   |    out    | 0b1           | Output UART TX line                                          |
| `PAD_O_SCLK`      | std_logic   |    out    | 0b0           | Output SPI serial clock                                      |
| `PAD_O_MOSI`      | std_logic   |    out    | 0b0           | Output SPI Master Output Slave Input                         |
| `PAD_I_MISO`      | std_logic   |    in     | -             | Input SPI Master In Slave Out                                |
| `PAD_O_CS_N`      | std_logic   |    out    | 0b1           | Output SPI Chip Select                                       |
| `PAD_O_VGA_HSYNC` | std_logic   |    out    | 0b0           | Horizontal sync signal output                                |
| `PAD_O_VGA_VSYNC` | std_logic   |    out    | 0b0           | Vertical sync signal output                                  |
| `PAD_O_VGA_RED`   | vector[3:0] |    out    | 0x0           | Red color channel output (blanked during inactive regions)   |
| `PAD_O_VGA_GREEN` | vector[3:0] |    out    | 0x0           | Green color channel output (blanked during inactive regions) |
| `PAD_O_VGA_BLUE`  | vector[3:0] |    out    | 0x0           | Blue color channel output (blanked during inactive regions)  |
| `PAD_I_SWITCH_0`  | std_logic   |    in     | -             | Input switch 0                                               |
| `PAD_I_SWITCH_1`  | std_logic   |    in     | -             | Input switch 1                                               |
| `PAD_I_SWITCH_2`  | std_logic   |    in     | -             | Input switch 2                                               |
| `PAD_I_SWITCH_3`  | std_logic   |    in     | -             | Input switch 3                                               |
| `PAD_I_SWITCH_4`  | std_logic   |    in     | -             | Input switch 4                                               |
| `PAD_I_SWITCH_5`  | std_logic   |    in     | -             | Input switch 5                                               |
| `PAD_I_SWITCH_6`  | std_logic   |    in     | -             | Input switch 6                                               |
| `PAD_I_SWITCH_7`  | std_logic   |    in     | -             | Input switch 7                                               |
| `PAD_O_LED_0`     | std_logic   |    out    | 0b0           | Asserted after the device has completed reset                |

</div>

______________________________________________________________________

## Architecture

### Clocks and Resets

The FPGA instantiates the [`clk_rst_manager`](../../ip/clk_rst_manager/doc/clk_rst_manager.md)
module with the following generics:

<div class="generics-table" markdown="1">

| Generic Name                  | Type      | Default Value | Description                                                        |
| ----------------------------- | --------- | ------------- | ------------------------------------------------------------------ |
| `G_BAD_ADDRESS_COUNTER_WIDTH` | positive  | 0d32          | Width of the bad address counter.                                  |
| `G_RST_PULSE_CYCLES`          | positive  | 0d3           | Minimum duration of the reset pulse in clock cycles                |
| `G_RST_POLARITY`              | std_logic | 0b1           | Polarity of 'RstIn'.                                               |
| `G_ASYNC_RST_OUTPUT`          | boolean   | false         | False -> Reset signal is asserted synchronously.                   |
| `G_RESYNC_NB_STAGES`          | positive  | 0d3           | Number of synchronization stages for the multi-stage synchronizer. |

</div>

### olo_intf_sync

The FPGA instantiates the
[`olo_intf_sync`](https://github.com/open-logic/open-logic/blob/main/doc/intf/olo_intf_sync.md)
module with the following generics:

<div class="generics-table" markdown="1">

| Generic Name   | Type      | Default Value | Description                                            |
| -------------- | --------- | ------------- | ------------------------------------------------------ |
| `Width_g`      | positive  | 0d3           | Number of data bits                                    |
| `RstLevel_g`   | std_logic | 0b000         | Value to set the synchronizer registers to upon reset. |
| `SyncStages_g` | positive  | 0b000         | Number of synchronization stages.                      |

</div>

### UART AXI Lite Bridge

The FPGA instantiates the [`uart`](../../ip/uart/doc/uart_axi_lite_bridge.md) module with the
following generics:

<div class="generics-table" markdown="1">

| Generic Name      | Type     | Default Value | Description                                    |
| ----------------- | -------- | ------------- | ---------------------------------------------- |
| `G_CLK_FREQ_HZ`   | positive | 0d50_000_000  | Clock frequency in Hz of `internal_clk`        |
| `G_BAUD_RATE_BPS` | positive | 0d115_200     | Baud rate in bps                               |
| `G_SAMPLING_RATE` | positive | 0d16          | Sampling rate (number of clock cycles per bit) |

</div>

The UART module is connected as master to the [`regblock`](../../ip/regblock/doc/regblock.md)
module, allowing it to access the registers defined in the
[`regblock`](../../ip/regblock/doc/regblock.md) through an AXI Lite interface.

### Regblock

The FPGA instantiates the [`regblock`](../../ip/regblock/doc/regblock.md) module.
The hardware input interface is wired as follows:

| Regblock input field `hwif_in`              | Source signal/value                                                                 | Notes                                                                                        |
| ------------------------------------------- | ----------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| `git_hash.hash.next_q`                      | [`G_GIT_ID`](#generics)                                                             | Git identifier at bitstream generation time.                                                 |
| `git_status.status.next_q`                  | [`G_GIT_STATUS`](#generics)                                                         | Git status at bitstream generation time.                                                     |
| `fpga_id.id.next_q`                         | [`G_FPGA_ID`](#generics)                                                            | FPGA identification value.                                                                   |
| `ios_status.reset_status.next_q`            | Constant `'1'`                                                                      | 1 after the device has completed reset and is operational.                                   |
| `ios_status.switch_7.next_q`                | Resynchronized `PAD_I_SWITCH_7`                                                     | Switch 7 input after resynchronizer.                                                         |
| `ios_status.switch_6.next_q`                | Resynchronized `PAD_I_SWITCH_6`                                                     | Switch 6 input after resynchronizer.                                                         |
| `ios_status.switch_5.next_q`                | Resynchronized `PAD_I_SWITCH_5`                                                     | Switch 5 input after resynchronizer.                                                         |
| `ios_status.switch_4.next_q`                | Resynchronized `PAD_I_SWITCH_4`                                                     | Switch 4 input after resynchronizer.                                                         |
| `ios_status.switch_3.next_q`                | Resynchronized `PAD_I_SWITCH_3`                                                     | Switch 3 input after resynchronizer.                                                         |
| `ios_status.switch_2.next_q`                | Resynchronized `PAD_I_SWITCH_2`                                                     | Switch 2 input after resynchronizer.                                                         |
| `ios_status.switch_1.next_q`                | Resynchronized `PAD_I_SWITCH_1`                                                     | Switch 1 input after resynchronizer.                                                         |
| `ios_status.switch_0.next_q`                | Resynchronized `PAD_I_SWITCH_0`                                                     | Switch 0 input after resynchronizer.                                                         |
| `bad_address_counter.count.incr`            | `'1'` on bad address access, otherwise `'0'`                                        | Increment pulse generated by the [`regblock`](../../ip/regblock/doc/regblock.md).            |
| `bad_address_counter.count.next_q`          | `hwif_out.bad_address_counter.count.value`                                          | Counter feedback from [`regblock`](../../ip/regblock/doc/regblock.md) output.                |
| `uart_start_bit_error_counter.count.next_q` | `hwif_out.uart_start_bit_error_counter.count.value`                                 | Counter feedback from [`regblock`](../../ip/regblock/doc/regblock.md) output.                |
| `uart_start_bit_error_counter.count.incr`   | Output `O_START_BIT_ERROR` from [`uart`](../../ip/uart/doc/uart_axi_lite_bridge.md) | Increment pulse generated by the [`uart`](../../ip/uart/doc/uart_axi_lite_bridge.md) module. |
| `uart_stop_bit_error_counter.count.next_q`  | `hwif_out.uart_stop_bit_error_counter.count.value`                                  | Counter feedback from [`regblock`](../../ip/regblock/doc/regblock.md) output.                |
| `uart_stop_bit_error_counter.count.incr`    | Output `O_STOP_BIT_ERROR` from [`uart`](../../ip/uart/doc/uart_axi_lite_bridge.md)  | Increment pulse generated by the [`uart`](../../ip/uart/doc/uart_axi_lite_bridge.md) module. |

The [`regblock`](../../ip/regblock/doc/regblock.md) module is connected as slave to the
[`uart`](../../ip/uart/doc/uart_axi_lite_bridge.md) module, allowing the UART to access the
registers defined in the [`regblock`](../../ip/regblock/doc/regblock.md) through an AXI Lite
interface.

### SPI Master

The FPGA instantiates the [`spi_master`](../../ip/spi/doc/spi_master.md) module with the following
generics:

<div class="generics-table" markdown="1">

| Generic Name     | Type      | Default Value | Description                                    |
| ---------------- | --------- | ------------- | ---------------------------------------------- |
| `G_CLK_FREQ_HZ`  | positive  | 0d50_000_000  | Clock frequency in Hz of `internal_clk`        |
| `G_SPI_FREQ_HZ`  | positive  | 0d1_000_000   | SPI clock frequency in Hz                      |
| `G_NB_DATA_BITS` | positive  | 0d8           | Number of data bits within the SPI transaction |
| `G_CLK_POLARITY` | std_logic | 0b0           | Generated SPI clock polarity                   |
| `G_CLK_PHASE`    | std_logic | 0b0           | Generated SPI clock phase                      |

</div>

### VGA

The FPGA instantiates the [`vga_controller`](../../ip/vga/doc/vga_controller.md) module with the
following generics:

<div class="generics-table" markdown="1">

| Generic Name      | Type    | Default Value | Description                                |
| ----------------- | ------- | ------------- | ------------------------------------------ |
| `G_H_PIXELS`      | integer | 0d1024        | Horizontal resolution in pixels            |
| `G_H_FRONT_PORCH` | integer | 0d24          | Horizontal front porch in pixels           |
| `G_H_SYNC_PULSE`  | integer | 0d136         | Horizontal synchronization pulse in pixels |
| `G_H_BACK_PORCH`  | integer | 0d160         | Horizontal back porch in pixels            |
| `G_V_PIXELS`      | integer | 0d768         | Vertical resolution in pixels              |
| `G_V_FRONT_PORCH` | integer | 0d3           | Vertical front porch in pixels             |
| `G_V_SYNC_PULSE`  | integer | 0d6           | Vertical synchronization pulse in pixels   |
| `G_V_BACK_PORCH`  | integer | 0d29          | Vertical back porch in pixels              |

</div>
