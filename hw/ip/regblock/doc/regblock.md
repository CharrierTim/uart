# Registers

## Description

Internal FPGA registers with read/write registers accessible via the UART.
An UART-AXI4 Lite bridge is used to access these registers.

Documentation partially generated from the RDL file using the
[`generate_regblock.py`](https://github.com/CharrierTim/uart/blob/main/tools/peakrdl/script/generate_regblock.py)
script. The source description is
[`regblock.rdl`](https://github.com/CharrierTim/uart/blob/main/hw/ip/regblock/data/regblock.rdl),
and generated VHDL is placed in
[`hw/ip/regblock/rtl`](https://github.com/CharrierTim/uart/tree/main/hw/ip/regblock/rtl).

## Summary

| Name                                                                              | Offset | Length | Description                                                                                  |
| :-------------------------------------------------------------------------------- | :----- | :----: | :------------------------------------------------------------------------------------------- |
| regblock.[`git_hash`](#git_hash-register)                                         | `0x00` |   4    | Register indicating the git hash of the repository at the time of bitstream generation.      |
| regblock.[`git_status`](#git_status-register)                                     | `0x04` |   4    | Register indicating the git status of the repository at the time of bitstream generation.    |
| regblock.[`fpga_id`](#fpga_id-register)                                           | `0x08` |   4    | Register indicating the FPGA identification information.                                     |
| regblock.[`spi_tx_control`](#spi_tx_control-register)                             | `0x0C` |   4    | Register used to send data over SPI. Write 1 to tx_data_valid (bit 8) to request a transfer. |
| regblock.[`spi_rx_data`](#spi_rx_data-register)                                   | `0x10` |   4    | Register used to receive data over SPI.                                                      |
| regblock.[`vga_color_control`](#vga_color_control-register)                       | `0x14` |   4    | Register used to set the VGA output color.                                                   |
| regblock.[`ios_status`](#ios_status-register)                                     | `0x18` |   4    | Register used to read the input switches and reset status.                                   |
| regblock.[`bad_address_counter`](#bad_address_counter-register)                   | `0x1C` |   4    | Register used to count the number of bad address accesses.                                   |
| regblock.[`bad_address_reset_config`](#bad_address_reset_config-register)         | `0x20` |   4    | Register used to configure the bad address reset behavior.                                   |
| regblock.[`uart_start_bit_error_counter`](#uart_start_bit_error_counter-register) | `0x24` |   4    | Register used to count the number of UART start bit errors.                                  |
| regblock.[`uart_stop_bit_error_counter`](#uart_stop_bit_error_counter-register)   | `0x28` |   4    | Register used to count the number of UART stop bit errors.                                   |
| regblock.[`test_register_1`](#test_register_1-register)                           | `0xF8` |   4    | Register used to test a 32-bit read/write register with all bits used for data.              |
| regblock.[`test_register_2`](#test_register_2-register)                           | `0xFC` |   4    | Register used to test a 32-bit read/write register with all bits used for data.              |

## git_hash register

Register indicating the git hash of the repository at the time of bitstream generation.

* Offset: `0x00`
* Reset default: `-`
* Reset mask: `-`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "hash", "bits": 32, "attr": ["ro"], "rotate": 0}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name | Description                                      |
| :---: | :---: | :---: | :--- | :----------------------------------------------- |
| 31:0  |  ro   |   -   | hash | Git hash value when the bitstream was generated. |

</div>

## git_status register

Register indicating the git status of the repository at the time of bitstream generation. If the
value is 1, there were uncommitted changes in the repository (dirty), while if the value is 0, there
were no uncommitted changes (clean).

* Offset: `0x04`
* Reset default: `-`
* Reset mask: `0b0000_0000_0000_0000_0000_0000_0000_000-`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "status", "bits": 1, "attr": ["ro"], "rotate": -90}, {"bits": 31}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  |                Reset                 | Name   | Description                                                                            |
| :---: | :---: | :----------------------------------: | :----- | :------------------------------------------------------------------------------------- |
| 31:1  |       |                                      |        | Reserved                                                                               |
|   0   |  ro   | `0b0000000000000000000000000000000-` | status | Git status value: - 0: Clean (no uncommitted changes) - 1: Dirty (uncommitted changes) |

</div>

## fpga_id register

Register indicating the FPGA identification information.

* Offset: `0x08`
* Reset default: `-`
* Reset mask: `-`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "id", "bits": 32, "attr": ["ro"], "rotate": 0}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name | Description    |
| :---: | :---: | :---: | :--- | :------------- |
| 31:0  |  ro   |   -   | id   | FPGA ID value. |

</div>

## spi_tx_control register

Register used to send data over SPI. Write 1 to tx_data_valid (bit 8) to request a transfer.

* Offset: `0x0C`
* Reset default: `0x0`
* Reset mask: `0x1FF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "tx_data", "bits": 8, "attr": ["rw"], "rotate": 0}, {"name": "tx_data_valid", "bits": 1, "attr": ["rw"], "rotate": -90}, {"bits": 23}], "config": {"lanes": 1, "fontsize": 10, "vspace": 150}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name          | Description                                                                                                     |
| :---: | :---: | :---: | :------------ | :-------------------------------------------------------------------------------------------------------------- |
| 31:9  |       |       |               | Reserved                                                                                                        |
|   8   |  rw   | `0x0` | tx_data_valid | SPI transaction valid signal. Asserts for one cycle when written 1 and then clears back to 0 on the next cycle. |
|  7:0  |  rw   | `0x0` | tx_data       | TX data to be sent.                                                                                             |

</div>

## spi_rx_data register

Register used to receive data over SPI.

* Offset: `0x10`
* Reset default: `0x0`
* Reset mask: `0xFF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "rx_data", "bits": 8, "attr": ["ro"], "rotate": 0}, {"bits": 24}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name    | Description                |
| :---: | :---: | :---: | :------ | :------------------------- |
| 31:8  |       |       |         | Reserved                   |
|  7:0  |  ro   | `0x0` | rx_data | RX data received over SPI. |

</div>

## vga_color_control register

Register used to set the VGA output color.
The color is specified in RGB format, with 4 bits for each channel (red, green, blue).

* Offset: `0x14`
* Reset default: `0xF0`
* Reset mask: `0xFFF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "blue", "bits": 4, "attr": ["rw"], "rotate": 0}, {"name": "green", "bits": 4, "attr": ["rw"], "rotate": 0}, {"name": "red", "bits": 4, "attr": ["rw"], "rotate": 0}, {"bits": 20}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name  | Description                     |
| :---: | :---: | :---: | :---- | :------------------------------ |
| 31:12 |       |       |       | Reserved                        |
| 11:8  |  rw   | `0x0` | red   | Red channel intensity (0-15).   |
|  7:4  |  rw   | `0xF` | green | Green channel intensity (0-15). |
|  3:0  |  rw   | `0x0` | blue  | Blue channel intensity (0-15).  |

</div>

## ios_status register

Register used to read the input switches and reset status.

* Bits 0-7 correspond to switches 0-7, respectively.
* Bit 8 is 0 during reset and becomes 1 after reset completes.
* Offset: `0x18`
* Reset default: `0x0`
* Reset mask: `0x1FF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "switch_0", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "switch_1", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "switch_2", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "switch_3", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "switch_4", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "switch_5", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "switch_6", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "switch_7", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "reset_status", "bits": 1, "attr": ["ro"], "rotate": -90}, {"bits": 23}], "config": {"lanes": 1, "fontsize": 10, "vspace": 140}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name         | Description                                                           |
| :---: | :---: | :---: | :----------- | :-------------------------------------------------------------------- |
| 31:9  |       |       |              | Reserved                                                              |
|   8   |  ro   | `0x0` | reset_status | Indicates that the device has completed reset and is operational (1). |
|   7   |  ro   | `0x0` | switch_7     | Status of switch 7                                                    |
|   6   |  ro   | `0x0` | switch_6     | Status of switch 6                                                    |
|   5   |  ro   | `0x0` | switch_5     | Status of switch 5                                                    |
|   4   |  ro   | `0x0` | switch_4     | Status of switch 4                                                    |
|   3   |  ro   | `0x0` | switch_3     | Status of switch 3                                                    |
|   2   |  ro   | `0x0` | switch_2     | Status of switch 2                                                    |
|   1   |  ro   | `0x0` | switch_1     | Status of switch 1                                                    |
|   0   |  ro   | `0x0` | switch_0     | Status of switch 0                                                    |

</div>

## bad_address_counter register

Register used to count the number of bad address accesses.

* Offset: `0x1C`
* Reset default: `0x0`
* Reset mask: `0xFFFFFFFF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "count", "bits": 32, "attr": ["ro"], "rotate": 0}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name  | Description                                            |
| :---: | :---: | :---: | :---- | :----------------------------------------------------- |
| 31:0  |  ro   | `0x0` | count | Counter value, incremented on each bad address access. |

</div>

## bad_address_reset_config register

Register used to configure the bad address reset behavior.

* Offset: `0x20`
* Reset default: `0x14`
* Reset mask: `0x1FF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "max_bad_address_count", "bits": 8, "attr": ["rw"]}, {"name": "bad_address_rst_req_en", "bits": 1, "attr": ["rw"], "rotate": -90}, {"bits": 23}], "config": {"lanes": 1, "fontsize": 10, "vspace": 160}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset  | Name                                                                      | Description                                                    |
| :---: | :---: | :----: | :------------------------------------------------------------------------ | :------------------------------------------------------------- |
| 31:9  |       |        |                                                                           | Reserved                                                       |
|   8   |  rw   | `0x0`  | [bad_address_rst_req_en](#bad_address_reset_configbad_address_rst_req_en) | Enable bad address reset requests.                             |
|  7:0  |  rw   | `0x14` | [max_bad_address_count](#bad_address_reset_configmax_bad_address_count)   | Maximum allowed bad address count before a reset is requested. |

</div>

#### bad_address_reset_config.bad_address_rst_req_en

Configure reset requests from the bad address counter:

* 0: Disable bad address reset requests.
* 1: Request a reset when `bad_address_counter.count >=
    bad_address_reset_config.max_bad_address_count`.

#### bad_address_reset_config.max_bad_address_count

Reset threshold. When enabled, a reset is requested when the counter reaches or exceeds this value.

Defaults to `0d20` (`0x14`).

Range: `0d0` to `0d255` (`0x00` to `0xFF`)

## uart_start_bit_error_counter register

Register used to count the number of UART start bit errors.

* Offset: `0x24`
* Reset default: `0x0`
* Reset mask: `0xFFFFFFFF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "count", "bits": 32, "attr": ["ro"], "rotate": 0}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name  | Description                                             |
| :---: | :---: | :---: | :---- | :------------------------------------------------------ |
| 31:0  |  ro   | `0x0` | count | Counter value, incremented on each UART start bit error |

</div>

## uart_stop_bit_error_counter register

Register used to count the number of UART stop bit errors.

* Offset: `0x28`
* Reset default: `0x0`
* Reset mask: `0xFFFFFFFF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "count", "bits": 32, "attr": ["ro"], "rotate": 0}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name  | Description                                            |
| :---: | :---: | :---: | :---- | :----------------------------------------------------- |
| 31:0  |  ro   | `0x0` | count | Counter value, incremented on each UART stop bit error |

</div>

## test_register_1 register

Register used to test a 32-bit read/write register with all bits used for data.

* Offset: `0xF8`
* Reset default: `0x0`
* Reset mask: `0xFFFFFFFF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "test_bits", "bits": 32, "attr": ["rw"], "rotate": 0}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name      | Description |
| :---: | :---: | :---: | :-------- | :---------- |
| 31:0  |  rw   | `0x0` | test_bits | Test bits   |

</div>

## test_register_2 register

Register used to test a 32-bit read/write register with all bits used for data.

* Offset: `0xFC`
* Reset default: `0x0`
* Reset mask: `0xFFFFFFFF`

### Fields

<script type="WaveDrom">
{"reg": [{"name": "test_bits", "bits": 32, "attr": ["rw"], "rotate": 0}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
</script>

<div class="register-bits-table" markdown="1">

| Bits  | Type  | Reset | Name      | Description |
| :---: | :---: | :---: | :-------- | :---------- |
| 31:0  |  rw   | `0x0` | test_bits | Test bits   |

</div>
