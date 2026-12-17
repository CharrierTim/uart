# FPGA Integration Testbench

## Overview

The following figure depicts the Testbench:

<div data-drawio="jjDI2FbExjtfmwY8DEII" aria-label="Testbench Diagram"></div>

## Types

### t_reg

A record type defined in the shared `tb_reg_map_pkg` package and used by both the FPGA
and Regblock testbenches.

| Property      | Description                                                                                                                                                                                                                                                                                                                                       |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Type Name** | `t_reg`                                                                                                                                                                                                                                                                                                                                           |
| **Purpose**   | Register fields with address and default value                                                                                                                                                                                                                                                                                                    |
| **Fields**    | - `name` : `string` - Register name identifier<br><br>- `addr` : `std_logic_vector(REGBLOCK_MIN_ADDR_WIDTH - 1 downto 0)` - register address<br><br>- `data` : `std_logic_vector(REGBLOCK_DATA_WIDTH - 1 downto 0)` - 32-bit reset value<br><br>- `writable_bits_mask` : `std_logic_vector(REGBLOCK_DATA_WIDTH - 1 downto 0)` - writable-bit mask |

## Constants

### General constants

The following constants are defined:

| Name                           | Type         | Value                                                           | Description                              |
| ------------------------------ | ------------ | --------------------------------------------------------------- | ---------------------------------------- |
| `C_FREQ_HZ`                    | positive     | 0d100_000_000                                                   | Clock frequency                          |
| `C_CLK_PERIOD`                 | time         | 1 sec / `C_FREQ_HZ`                                             | Clock period                             |
| `C_GIT_ID`                     | vector[31:0] | `C_REG_GIT_HASH.data`                                           | Git identifier for DUT version tracking  |
| `C_GIT_STATUS`                 | std_logic    | `C_REG_GIT_STATUS.data(0)`                                      | Git status for DUT version tracking      |
| `C_FPGA_ID`                    | vector[31:0] | `C_REG_FPGA_ID.data`                                            | FPGA identifier for DUT version tracking |
| `C_UART_BAUD_RATE_BPS`         | positive     | 0d115_200                                                       | UART baud rate in bits per second        |
| `C_UART_BIT_TIME`              | time         | 1 sec / `C_UART_BAUD_RATE_BPS`                                  | Time duration for one UART bit           |
| `C_UART_BIT_TIME_ACCURACY`     | time         | 0. 01 * `C_UART_BIT_TIME`                                       | UART bit timing tolerance (1%)           |
| `C_UART_WRITE_NB_BITS`         | positive     | 10 * 12                                                         | Total bits for UART write command        |
| `C_UART_WRITE_CMD_TIME`        | time         | `C_UART_BIT_TIME` * `C_UART_WRITE_NB_BITS`                      | Total time for UART write command        |
| `C_UART_READ_NB_BITS`          | positive     | 10 * 13                                                         | Total bits for UART read command         |
| `C_UART_READ_CMD_TIME`         | time         | `C_UART_BIT_TIME` * `C_UART_READ_NB_BITS`                       | Total time for UART read command         |
| `C_SPI_FREQ_HZ`                | positive     | 0d1_000_000                                                     | SPI SLCK frequency                       |
| `C_SPI_BIT_TIME`               | time         | 1 sec / `C_SPI_FREQ_HZ`                                         | SPI baud rate in bits per second         |
| `C_SPI_BIT_TIME_ACCURACY`      | time         | 0.01 * `C_SPI_BIT_TIME`                                         | SPI bit timing tolerance (1%)            |
| `C_SPI_NB_DATA_BITS`           | positive     | 8                                                               | Total bits in SPI transaction            |
| `C_SPI_TRANSACTION_TIME`       | time         | (`C_SPI_NB_DATA_BITS` + 2) * `C_SPI_BIT_TIME`                   | SPI transaction time                     |
| `C_H_VGA_PIXEL_FREQUENCY`      | integer      | 0d65_000_000                                                    | VGA pixel clock frequency                |
| `C_H_VGA_PIXEL_BIT_TIME`       | time         | 1 sec / `C_H_VGA_PIXEL_FREQUENCY`                               | VGA pixel clock period                   |
| `C_H_PIXELS`                   | integer      | 0d1024                                                          | VGA active display width (pixels)        |
| `C_H_FRONT_PORCH`              | integer      | 0d24                                                            | VGA horizontal front porch (pixels)      |
| `C_H_SYNC_PULSE`               | integer      | 0d136                                                           | VGA horizontal sync pulse width (pixels) |
| `C_H_BACK_PORCH`               | integer      | 0d160                                                           | VGA horizontal back porch (pixels)       |
| `C_H_HSYNC_HIGH`               | integer      | `C_H_PIXELS` + `C_H_FRONT_PORCH` + `C_H_BACK_PORCH`             | VGA horizontal sync high period (pixels) |
| `C_H_WHOLE_LINE`               | integer      | `C_H_SYNC_PULSE` + `C_H_HSYNC_HIGH`                             | VGA total horizontal line (pixels)       |
| `C_H_SYNC_PULSE_TIME`          | time         | `C_H_SYNC_PULSE` * `C_H_VGA_PIXEL_BIT_TIME`                     | VGA horizontal sync pulse duration       |
| `C_H_SYNC_PULSE_TIME_ACCURACY` | time         | `0.01 * C_H_SYNC_PULSE * C_H_VGA_PIXEL_BIT_TIME`                | VGA horizontal sync pulse tolerance      |
| `C_H_HSYNC_HIGH_TIME`          | time         | `C_H_HSYNC_HIGH` * `C_H_VGA_PIXEL_BIT_TIME`                     | VGA horizontal sync high duration        |
| `C_H_HSYNC_HIGH_TIME_ACCURACY` | time         | `0.01 * C_H_HSYNC_HIGH * C_H_VGA_PIXEL_BIT_TIME`                | VGA horizontal sync high tolerance       |
| `C_H_WHOLE_LINE_TIME`          | time         | `C_H_SYNC_PULSE_TIME` + `C_H_HSYNC_HIGH_TIME`                   | VGA total horizontal line duration       |
| `C_H_WHOLE_LINE_TIME_ACCURACY` | time         | `C_H_SYNC_PULSE_TIME_ACCURACY` + `C_H_HSYNC_HIGH_TIME_ACCURACY` | VGA total horizontal line tolerance      |
| `C_V_VGA_PIXEL_FREQUENCY`      | integer      | `C_H_VGA_PIXEL_FREQUENCY` / `C_H_WHOLE_LINE`                    | VGA line frequency (Hz)                  |
| `C_V_VGA_PIXEL_BIT_TIME`       | time         | 1 sec / `C_V_VGA_PIXEL_FREQUENCY`                               | VGA line period                          |
| `C_V_PIXELS`                   | integer      | 0d768                                                           | VGA active display height (lines)        |
| `C_V_FRONT_PORCH`              | integer      | 0d3                                                             | VGA vertical front porch (lines)         |
| `C_V_SYNC_PULSE`               | integer      | 0d6                                                             | VGA vertical sync pulse width (lines)    |
| `C_V_BACK_PORCH`               | integer      | 0d29                                                            | VGA vertical back porch (lines)          |
| `C_V_HSYNC_HIGH`               | integer      | `C_V_PIXELS` + `C_V_FRONT_PORCH` + `C_V_BACK_PORCH`             | VGA vertical sync high period (lines)    |
| `C_V_WHOLE_LINE`               | integer      | `C_V_SYNC_PULSE` + `C_V_HSYNC_HIGH`                             | VGA total vertical frame (lines)         |
| `C_V_SYNC_PULSE_TIME`          | time         | `C_V_SYNC_PULSE` * `C_V_VGA_PIXEL_BIT_TIME`                     | VGA vertical sync pulse duration         |
| `C_V_SYNC_PULSE_TIME_ACCURACY` | time         | `0.01 * C_V_SYNC_PULSE * C_V_VGA_PIXEL_BIT_TIME`                | VGA vertical sync pulse tolerance        |
| `C_V_HSYNC_HIGH_TIME`          | time         | `C_V_HSYNC_HIGH` * `C_V_VGA_PIXEL_BIT_TIME`                     | VGA vertical sync high duration          |
| `C_V_HSYNC_HIGH_TIME_ACCURACY` | time         | `0.01 * C_V_HSYNC_HIGH * C_V_VGA_PIXEL_BIT_TIME`                | VGA vertical sync high tolerance         |
| `C_V_WHOLE_LINE_TIME`          | time         | `C_V_SYNC_PULSE_TIME` + `C_V_HSYNC_HIGH_TIME`                   | VGA total vertical frame duration        |
| `C_V_WHOLE_LINE_TIME_ACCURACY` | time         | `C_V_SYNC_PULSE_TIME_ACCURACY` + `C_V_HSYNC_HIGH_TIME_ACCURACY` | VGA total vertical frame tolerance       |
| `C_VGA_VECTOR_TEST_1`          | vector[11:0] | x"ABC"                                                          | Test vector for VGA output verification  |
| `C_VGA_VECTOR_TEST_2`          | vector[11:0] | x"123"                                                          | Test vector for VGA output verification  |
| `C_VGA_VECTOR_TEST_3`          | vector[11:0] | x"F0F"                                                          | Test vector for VGA output verification  |

### Registers

The following registers are defined as [`t_reg`](#t_reg):

| Name                             | Address | Reset Value   |
| -------------------------------- | ------- | ------------- |
| `C_REG_GIT_HASH`                 | `0x00`  | `0xDEAD_BEEF` |
| `C_REG_GIT_STATUS`               | `0x04`  | `0x0000_0001` |
| `C_REG_FPGA_ID`                  | `0x08`  | `0x1234_5678` |
| `C_REG_SPI_TX_CONTROL`           | `0x0C`  | `0x0000_0000` |
| `C_REG_SPI_RX_DATA`              | `0x10`  | `0x0000_0000` |
| `C_REG_VGA_COLOR_CONTROL`        | `0x14`  | `0x0000_00F0` |
| `C_REG_IOS_STATUS`               | `0x18`  | `0x0000_0100` |
| `C_REG_BAD_ADDRESS_COUNTER`      | `0x1C`  | `0x0000_0000` |
| `C_REG_BAD_ADDRESS_RESET_CONFIG` | `0x20`  | `0x0000_0014` |
| `C_REG_START_BIT_ERROR_COUNTER`  | `0x24`  | `0x0000_0000` |
| `C_REG_STOP_BIT_ERROR_COUNTER`   | `0x28`  | `0x0000_0000` |
| `C_REG_TEST_REGISTER_1`          | `0xF8`  | `0x0000_0000` |
| `C_REG_TEST_REGISTER_2`          | `0xFC`  | `0x0000_0000` |

## Processes

______________________________________________________________________

### Process `p_check_uart_timings`

#### Description

Verifies UART TX timings by transmitting test data `0x5555` and measuring bit durations.

**Data Conversion:**

* Test data `0x5555` contains four `'5'` characters
* Each `'5'` is converted to ASCII → `0x35` (binary: `00110101`)

**UART Frame Structure:**

Each character is transmitted as a 10-bit frame:

```raw
[Start] [Bit0 Bit1 Bit2 Bit3 Bit4 Bit5 Bit6 Bit7] [Stop]
  0       1    0    1    0    1    1    0    0      1
          └─────────── LSB to MSB ───────────┘
```

The diagram below shows the waveform and which falling/rising edges are awaited:

<script type="WaveDrom">
{
    "signal": [
        {
            "name": "",
            "node": "....R...S...T."
        },
        {
            "name": "UART_TX",
            "wave": "1..010101.0.1|",
            "node": "...abcdef.g.h."
        },
        {
            "name": "",
            "node": "...ABCDEF.G.H."
        }
    ],
    "edge": [
        "R<->S 0x5",
        "S<->T 0x3",
        "A+B Start",
        "B+C 1 bit",
        "C+D 1 bit",
        "D+E 1 bit",
        "E+F 1 bit",
        "F+G 2 bits",
        "G+H 2 bits"
    ]
}
</script>

In total, it is repeated four times.

#### Parameters

The process defines two variables:

| Parameter          | Type   | Default | Description                                      |
| ------------------ | ------ | ------- | ------------------------------------------------ |
| `v_start_time`     | `time` | -       | The start time of the measurement                |
| `v_start_bit_time` | `time` | -       | The start time of the measurement of a bit state |

#### Steps

1. **Wait for the start of UART timings check**

    * Wait for a rising edge on signal `tb_check_uart_timings`
    * Log info message: "Checking UART timings on TX with value 0x5555"

1. **For each byte (1 to 4)**

    * **Wait for start bit**
        * Wait for falling edge on `tb_pad_o_uart_tx` (a)
        * Set `v_start_bit_time` to current time
        * If first byte, set `v_start_time` to current time
    * Wait for a rising edge on signal `tb_pad_o_uart_tx` (b)
    * Check that `(now - v_start_bit_time)` is in time range `C_UART_BIT_TIME` ±
        `C_UART_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)
    * Set `v_start_bit_time` to current time
    * Wait for a falling edge on signal `tb_pad_o_uart_tx` (c)
    * Check that `(now - v_start_bit_time)` is in time range `C_UART_BIT_TIME` ±
        `C_UART_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)
    * Set `v_start_bit_time` to current time
    * Wait for a rising edge on signal `tb_pad_o_uart_tx` (d)
    * Check that `(now - v_start_bit_time)` is in time range `C_UART_BIT_TIME` ±
        `C_UART_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)
    * Set `v_start_bit_time` to current time
    * Wait for a falling edge on signal `tb_pad_o_uart_tx` (e)
    * Check that `(now - v_start_bit_time)` is in time range `C_UART_BIT_TIME` ±
        `C_UART_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)
    * Set `v_start_bit_time` to current time
    * Wait for a rising edge on signal `tb_pad_o_uart_tx` (f)
    * Check that `(now - v_start_bit_time)` is in time range `C_UART_BIT_TIME` ±
        `C_UART_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)
    * Set `v_start_bit_time` to current time
    * Wait for a falling edge on signal `tb_pad_o_uart_tx` (g)
    * Check that `(now - v_start_bit_time)` is in time range `2. 0 * C_UART_BIT_TIME` ±
        `2.0 * C_UART_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)
    * Set `v_start_bit_time` to current time
    * Wait for a rising edge on signal `tb_pad_o_uart_tx` (h)
    * Check that `(now - v_start_bit_time)` is in time range `2.0 * C_UART_BIT_TIME` ±
        `2.0 * C_UART_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)
    * Set `v_start_bit_time` to current time

1. **Verify total elapsed time**

    * Check that `(now - v_start_time)` is in time range 9 * 4 `C_UART_BIT_TIME` ±
        `C_UART_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)

______________________________________________________________________

### Process `p_check_spi_timings`

#### Description

Verifies SPI clock timings.

Currently only verifies SPI clock timings.

The diagram below shows the waveform and which rising edges are awaited:

<script type="WaveDrom">
{
    "signal": [
        {
            "name": "",
            "node": "..R.............S.."
        },
        {
            "name": "O_SCLK",
            "wave": "0.1010101010101010|",
            "node": "..a.b.c.d.e.f.g.h.."
        },
        {
            "name": "",
            "node": "..A.B.C.D.E.F.G.H.."
        }
    ],
    "edge": [
        "R<->S 7 periods",
        "A+B 1 cycle",
        "B+C 1 cycle",
        "C+D 1 cycle",
        "D+E 1 cycle",
        "E+F 1 cycle",
        "F+G 1 cycle",
        "G+H 1 cycle"
    ]
}
</script>

#### Parameters

The process defines two variables:

| Parameter          | Type   | Default | Description                                      |
| ------------------ | ------ | ------- | ------------------------------------------------ |
| `v_start_time`     | `time` | -       | The start time of the measurement                |
| `v_start_bit_time` | `time` | -       | The start time of the measurement of a bit state |

#### Steps

1. **Wait for the start of SPI timings check**

    * Wait for a rising edge on signal `tb_check_spi_timings`

1. **For each bit (1 to 8)**

    * Wait for a rising edge on signal `tb_pad_o_sclk` (a to h)
    * If first bit (`bits = 1`):
        * Set `v_start_time` to current time
        * Set `v_start_bit_time` to current time
    * Else:
        * Check that `(now - v_start_bit_time)` is in time range `C_SPI_BIT_TIME` ±
            `C_SPI_BIT_TIME_ACCURACY` with procedure
            [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)
        * Set `v_start_bit_time` to current time

1. **Verify total elapsed time**

    * Check that `(now - v_start_time)` is in time range `7 * C_SPI_BIT_TIME` ±
        `7 * C_SPI_BIT_TIME_ACCURACY` with procedure
        [`proc_check_time_in_range`](#procedure-proc_check_time_in_range)

______________________________________________________________________

### Process `p_check_hsync_timings`

#### Description

This process verifies the VGA horizontal synchronization (HSYNC) timing.

<div data-drawio="asQmnde3uVwlkt7J2dOQ" aria-label="VGA Horizontal Timings"></div>

#### Parameters

The process defines two variables:

| Parameter          | Type   | Default | Description                                      |
| ------------------ | ------ | ------- | ------------------------------------------------ |
| `v_start_time`     | `time` | -       | The start time of the measurement                |
| `v_start_bit_time` | `time` | -       | The start time of the measurement of a bit state |

#### Steps

1. **Wait for the start of HSYNC timings check**

    * Wait for a rising edge on signal `tb_check_hsync_timings`

1. **Measure HSYNC pulse width (sync pulse duration)**

    * Wait for falling edge on `tb_pad_o_vga_hsync` (start of sync pulse)
    * Capture both `v_start_time` and `v_start_bit_time` as baseline
    * Wait for rising edge on `tb_pad_o_vga_hsync` (end of sync pulse)
    * Validate sync pulse duration against `C_H_SYNC_PULSE_TIME` ± `C_H_SYNC_PULSE_TIME_ACCURACY`
    * Update `v_start_bit_time` to current time

1. **Measure HSYNC high period and total line time**

    * Wait for next falling edge on `tb_pad_o_vga_hsync` (completion of one horizontal line)
    * **Validate high period**: Check time since last edge against `C_H_HSYNC_HIGH_TIME` ±
        `C_H_HSYNC_HIGH_TIME_ACCURACY`
    * **Validate complete line time**: Check time since initial `v_start_time` against
        `C_H_WHOLE_LINE_TIME` ± `C_H_WHOLE_LINE_TIME_ACCURACY`

______________________________________________________________________

### Process `p_check_vsync_timings`

#### Description

This process verifies the VGA vertical synchronization (VSYNC) timing.

<div data-drawio="ve_QyDLjLM1akHPh_TKs" aria-label="VGA Vertical Timings"></div>

#### Parameters

The process defines two variables:

| Parameter          | Type   | Default | Description                                      |
| ------------------ | ------ | ------- | ------------------------------------------------ |
| `v_start_time`     | `time` | -       | The start time of the measurement                |
| `v_start_bit_time` | `time` | -       | The start time of the measurement of a bit state |

#### Steps

1. **Wait for the start of HSYNC timings check**

    * Wait for a rising edge on signal `tb_check_vsync_timings`

1. **Measure HSYNC pulse width (sync pulse duration)**

    * Wait for falling edge on `tb_pad_o_vga_vsync` (start of sync pulse)
    * Capture both `v_start_time` and `v_start_bit_time` as baseline
    * Wait for rising edge on `tb_pad_o_vga_vsync` (end of sync pulse)
    * Validate sync pulse duration against `C_V_SYNC_PULSE_TIME` ± `C_V_SYNC_PULSE_TIME_ACCURACY`
    * Update `v_start_bit_time` to current time

1. **Measure HSYNC high period and total line time**

    * Wait for next falling edge on `tb_pad_o_vga_vsync`
    * **Validate high period**: Check time since last edge against `C_V_HSYNC_HIGH_TIME` ±
        `C_V_HSYNC_HIGH_TIME_ACCURACY`
    * **Validate complete frame time**: Check time since initial `v_start_time` against
        `C_V_WHOLE_LINE_TIME` ± `C_V_WHOLE_LINE_TIME_ACCURACY`

## Procedures

______________________________________________________________________

### Procedure `proc_check_time_in_range`

#### Description

This procedure performs a range check to verify that `time_to_check` is within
`expected_time ± accuracy`.

#### Parameters

| Parameter       | Type     | Default | Description                                                 |
| --------------- | -------- | ------- | ----------------------------------------------------------- |
| `time_to_check` | `time`   | -       | The actual time value to be validated                       |
| `expected_time` | `time`   | -       | The target/expected time value                              |
| `accuracy`      | `time`   | -       | The acceptable deviation (tolerance) from the expected time |
| `message`       | `string` | `""`    | Optional custom message prefix for the assertion output     |

#### Steps

1. **Perform Range Check**
    * Check that `abs(time_to_check - expected_time) <= accuracy` with procedure `check`

______________________________________________________________________

### Procedure `proc_reset_dut`

#### Description

This procedure puts all the testbench signals into a known state.

#### Parameters

| Parameter        | Type       | Default | Description                    |
| ---------------- | ---------- | ------- | ------------------------------ |
| `c_clock_cycles` | `positive` | 50      | Number of clock cycles to wait |

#### Steps

1. **Reset the DUT by Setting Input State to All Zeros**

    * Set `tb_pad_i_rst_h` to `1`
    * Set `tb_i_uart_select` to `0`
    * Set `tb_i_uart_rx_manual` to `0`
    * Set `tb_pad_i_switch_0` to `0`
    * Set `tb_pad_i_switch_1` to `0`
    * Set `tb_pad_i_switch_2` to `0`
    * Set `tb_i_read_address` to `0x00`
    * Set `tb_i_read_address_valid` to `0`
    * Set `tb_i_write_address` to `0x00`
    * Set `tb_i_write_data` to `0x0000`
    * Set `tb_i_write_valid` to `0`
    * Set `tb_check_uart_timings` to `0`
    * Set `tb_check_spi_timings` to `0`

1. **Wait for the Specified Number of Clock Cycles**

    * Wait for `c_clock_cycles * C_CLK_PERIOD`

1. **De-assert Reset**

    * Set `tb_pad_i_rst_h` to `0`

1. **Wait for the DUT to Settle**

    * Wait for 5 ns

______________________________________________________________________

### Procedure `proc_uart_send_byte`

#### Description

This procedure sends a byte via UART using the manually driven line.

#### Parameters

| Parameter      | Type          | Default | Description            |
| -------------- | ------------- | ------- | ---------------------- |
| `uart_rx`      | `std_logic`   | -       | The UART line to drive |
| `byte_to_send` | `vector[7:0]` | -       | The byte to send       |

#### Steps

1. **Ensure the Manual UART is Selected**

    * If `tb_i_uart_select = 0`:
        * Set `tb_i_uart_select` to `1`
        * Wait for 200 ns

1. **Send the Start Bit**

    * Set `uart_rx` to `0`
    * Wait for `C_UART_BIT_TIME`

1. **Send the Data Bits (LSB to MSB)**

    * For `bit_idx` in `byte_to_send'low` to `byte_to_send'high`:
        * Set `uart_rx` to `byte_to_send(bit_idx)`
        * Wait for `C_UART_BIT_TIME`

1. **Send the Stop Bit**

    * Set `uart_rx` to `1`
    * Wait for 1. 1 × `C_UART_BIT_TIME`

______________________________________________________________________

### Procedure `proc_uart_write`

#### Description

This procedure writes a value to a specified UART register.

#### Parameters

| Parameter | Type              | Default | Description                        |
| --------- | ----------------- | ------- | ---------------------------------- |
| `reg`     | [`t_reg`](#t_reg) | -       | The register to write to           |
| `value`   | `vector[15:0]`    | -       | The value to write to the register |

#### Steps

1. **Ensure the Model UART is Selected**

    * If `tb_i_uart_select = 1`:
        * Set `tb_i_uart_select` to `0`
        * Wait for 200 ns

1. **Set Up the Write Operation**

    * Set `tb_i_write_address` to `reg.addr`
    * Set `tb_i_write_data` to `value`
    * Set `tb_i_write_valid` to `1`

1. **Wait and De-assert the Valid Flag**

    * Wait for 200 ns
    * Set `tb_i_write_valid` to `0`

1. **Wait for the Write Operation to Complete**

    * Wait for 1.1 × `C_UART_WRITE_CMD_TIME`

______________________________________________________________________

### Procedure `proc_uart_read`

#### Description

This procedure reads a value from a specified UART register.

#### Parameters

| Parameter | Type              | Default | Description               |
| --------- | ----------------- | ------- | ------------------------- |
| `reg`     | [`t_reg`](#t_reg) | -       | The register to read from |

#### Steps

1. **Ensure the Model UART is Selected**

    * If `tb_i_uart_select = 1`:
        * Set `tb_i_uart_select` to `0`
        * Wait for 200 ns

1. **Wait Before Starting the Read**

    * Wait for 500 ns (to avoid simulation stuck)

1. **Set Up the Read Operation**

    * Set `tb_i_read_address` to `reg.addr`
    * Set `tb_i_read_address_valid` to `1`

1. **Wait for the Read Operation to Complete**

    * Wait for a rising edge on signal `tb_o_read_data_valid`

1. **De-assert the Read Valid Signal**

    * Set `tb_i_read_address_valid` to `0`

______________________________________________________________________

### Procedure `proc_uart_check`

#### Description

This procedure checks if the read value from a specified UART register matches the expected value.

#### Parameters

| Parameter        | Type              | Default | Description                           |
| ---------------- | ----------------- | ------- | ------------------------------------- |
| `reg`            | [`t_reg`](#t_reg) | -       | The register to check                 |
| `expected_value` | `vector[15:0]`    | -       | The expected value to compare against |

#### Steps

1. **Read the Register Value**

    * Read the register `reg` value with procedure [`proc_uart_read`](#procedure-proc_uart_read)

1. **Check the Returned Value**

    * Check that the returned value `tb_o_read_data` equals `expected_value` with the procedure
        `check_equal`

______________________________________________________________________

### Procedure `proc_uart_check_default_value`

#### Description

This procedure checks if the default value of a specified UART register matches the expected reset
value.

#### Parameters

| Parameter | Type              | Default | Description           |
| --------- | ----------------- | ------- | --------------------- |
| `reg`     | [`t_reg`](#t_reg) | -       | The register to check |

#### Steps

1. **Check the Default Value Against the Register's Reset Value**
    * Check that the value after reset is equal to the one specified in `reg.data` with the
        procedure [`proc_uart_check`](#procedure-proc_uart_check)

______________________________________________________________________

### Procedure `proc_uart_check_read_only`

#### Description

This procedure checks if a specified UART register is read-only by attempting to write to it and
verifying that the value remains unchanged.

#### Parameters

| Parameter | Type              | Default | Description           |
| --------- | ----------------- | ------- | --------------------- |
| `reg`     | [`t_reg`](#t_reg) | -       | The register to check |

#### Steps

1. **Attempt to Write an Incorrect Value to the Register**

    * Write the data `not(reg.data)` to the register address `reg.addr` with procedure
        [`proc_uart_write`](#procedure-proc_uart_write)

1. **Check if the Register Value Remains Unchanged**

    * Read back the register and check if the register value remains unchanged with procedure
        [`proc_uart_check`](#procedure-proc_uart_check)

______________________________________________________________________

### Procedure `proc_uart_check_read_write`

#### Description

This procedure checks if a specified UART register is read-write by writing a value to it and
verifying that the value is correctly updated.

#### Parameters

| Parameter        | Type              | Default | Description                                         |
| ---------------- | ----------------- | ------- | --------------------------------------------------- |
| `reg`            | [`t_reg`](#t_reg) | -       | The register to check                               |
| `expected_value` | `vector[15:0]`    | -       | The expected value to compare against after writing |

#### Steps

1. **Write the Inverted Default Value to the Register**

    * Write the data `not(reg.data)` to the register address `reg.addr` with procedure
        [`proc_uart_write`](#procedure-proc_uart_write)

1. **Check if the Register Value is Updated Correctly**

    * Read back the register and check if the register value is matching `expected_value` with
        procedure [`proc_uart_check`](#procedure-proc_uart_check)

______________________________________________________________________

### Procedure `proc_spi_write`

#### Description

Writes a byte value to the SPI master module via UART register interface.

#### Parameters

| Parameter | Type          | Default | Description                    |
| --------- | ------------- | ------- | ------------------------------ |
| `value`   | `vector[7:0]` | -       | 8-bit data to transmit via SPI |

#### Steps

1. **Reset C_REG_SPI_TX for Rising Edge Detection**

    * Write `0x0000` to register `C_REG_SPI_TX` with procedure
        [`proc_uart_write`](#procedure-proc_uart_write)

1. **Write the Data with Valid Flag Set**

    * Write `(7b0 & 1b1 & value)` to the register `C_REG_SPI_TX` with procedure
        [`proc_uart_write`](#procedure-proc_uart_write)

______________________________________________________________________

### Procedure `proc_spi_check`

#### Description

Writes a value to SPI master and verifies correct transmission and reception.

#### Parameters

| Parameter | Type          | Default | Description                       |
| --------- | ------------- | ------- | --------------------------------- |
| `value`   | `vector[7:0]` | -       | 8-bit data to transmit and verify |

#### Steps

1. **Write Data to SPI**

    * Start an SPI transaction with procedure [`proc_spi_write`](#procedure-proc_spi_write)

1. **Retrieve Data from SPI Slave Stream**

    * Pop data from `C_SLAVE_STREAM` into `v_spi_slave_data` (MOSI path verification)

1. **Verify MOSI Path**

    * Check that `v_spi_slave_data` equals `value` with procedure `check_equal`

1. **Read and Verify MISO Register Data**

    * Check that sampled SPI data from slave is matching the one decoded in the `REG_SPI_RX`
        register with procedure [`proc_uart_check`](#procedure-proc_uart_check)

______________________________________________________________________

### Procedure `proc_vga_check_outputs`

#### Description

Checks the VGA output signals for a given expected color value.
Should wait for the next frame but currently just checks the output signals without synchronization,
which may lead to false negatives if the value is updated in the middle of a frame.

#### Parameters

| Parameter | Type           | Default | Description                      |
| --------- | -------------- | ------- | -------------------------------- |
| `value`   | `vector[11:0]` | -       | 12-bit RGBdata to set and verify |

#### Steps

1. **Write Data to VGA register**

    * Write `value` to the register `C_REG_VGA_CTRL` with procedure
        [`proc_uart_write`](#procedure-proc_uart_write)

1. **Check VGA Output Signals**

    * Check that `tb_o_vga_red` equals `value(11 downto 8)` with procedure `check_equal`
    * Check that `tb_o_vga_green` equals `value(7 downto 4)` with procedure `check_equal`
    * Check that `tb_o_vga_blue` equals `value(3 downto 0)` with procedure `check_equal`
