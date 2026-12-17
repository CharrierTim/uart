# FPGA Integration Testcases

## Related IP Testcases

* [Clock and Reset Manager](../../ip/clk_rst_manager/doc/tb_clk_rst_manager.md)
* [Regblock](../../ip/regblock/doc/tb_regblock.md)
* [SPI Master](../../ip/spi/doc/tb_spi_master.md)
* [UART](../../ip/uart/doc/tb_uart.md)
* [VGA Controller](../../ip/vga/doc/tb_vga_controller.md)

The testcases below cover the FPGA integration bench.

______________________________________________________________________

## Testcase 01: `test_top_fpga_registers`

### Description

Checks default values and access rights for the FPGA identity, UART error-counter,
and test registers.

### Steps

1. **Reset the DUT**

    * Call [`proc_reset_dut`](tb_top_fpga.md#procedure-proc_reset_dut)
    * Wait for 100 µs

1. **Check Default Register Values**

    * For each register:

        * [`C_REG_GIT_HASH`](../../ip/regblock/doc/regblock.md#git_hash-register)
        * [`C_REG_GIT_STATUS`](../../ip/regblock/doc/regblock.md#git_status-register)
        * [`C_REG_FPGA_ID`](../../ip/regblock/doc/regblock.md#fpga_id-register)
        * [`C_REG_START_BIT_ERROR_COUNTER`](../../ip/regblock/doc/regblock.md#uart_start_bit_error_counter-register)
        * [`C_REG_STOP_BIT_ERROR_COUNTER`](../../ip/regblock/doc/regblock.md#uart_stop_bit_error_counter-register)
        * [`C_REG_TEST_REGISTER_1`](../../ip/regblock/doc/regblock.md#test_register_1-register)
        * [`C_REG_TEST_REGISTER_2`](../../ip/regblock/doc/regblock.md#test_register_2-register)

        Call [the default-value check](tb_top_fpga.md#procedure-proc_uart_check_default_value)
        and verify value after reset.

1. **Verify Read-Only Registers**

    * For each read-only register (same as above except for `C_REG_TEST_REGISTER_1` and
        `C_REG_TEST_REGISTER_2`):
        * Call [`proc_uart_check_read_only`](tb_top_fpga.md#procedure-proc_uart_check_read_only).

1. **Verify Read-Write Registers**

    * Check [`C_REG_TEST_REGISTER_1`](../../ip/regblock/doc/regblock.md#test_register_1-register):
        * Write `not C_REG_TEST_REGISTER_1.data` with
            [`proc_uart_write`](tb_top_fpga.md#procedure-proc_uart_write).
        * Read back and verify value with
            [`proc_uart_check`](tb_top_fpga.md#procedure-proc_uart_check).
    * Check [`C_REG_TEST_REGISTER_2`](../../ip/regblock/doc/regblock.md#test_register_2-register):
        * Write `not C_REG_TEST_REGISTER_2.data` with
            [`proc_uart_write`](tb_top_fpga.md#procedure-proc_uart_write).
        * Read back and verify value with
            [`proc_uart_check`](tb_top_fpga.md#procedure-proc_uart_check).

1. **Write and Verify Custom Value**

    * Write `0x1234_ABCD` to
        [`C_REG_TEST_REGISTER_1`](../../ip/regblock/doc/regblock.md#test_register_1-register).
    * Read back and check value is `0x1234_ABCD`.
    * Write `0x6789_EF01` to
        [`C_REG_TEST_REGISTER_2`](../../ip/regblock/doc/regblock.md#test_register_2-register).
    * Read back and check value is `0x6789_EF01`.

______________________________________________________________________

## Testcase 02: `test_uart_robustness`

### Description

Tests UART robustness with invalid start/stop bits, malformed command framing,
timing verification, and UART error-counter behavior.

### Steps

1. **Reset the DUT**

    * Call [`proc_reset_dut`](tb_top_fpga.md#procedure-proc_reset_dut)
    * Wait for 100 µs

1. **Send Read Command With Invalid Start Bit in 'R'**

    * Set manual UART: `tb_i_uart_select` to `1`
    * Manipulate `tb_i_uart_rx_manual` as follows:
     1. Set to `0`, wait 0.25 × `C_UART_BIT_TIME` (invalid start bit)
     1. Set to `1`, wait 0.75 × `C_UART_BIT_TIME`
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 0)
     1. Set to `1`, wait `C_UART_BIT_TIME` (bit 1)
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 2)
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 3)
     1. Set to `1`, wait `C_UART_BIT_TIME` (bit 4)
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 5)
     1. Set to `1`, wait `C_UART_BIT_TIME` (bit 6)
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 7)
     1. Send stop bit (`1`), 1.1 × wait `C_UART_BIT_TIME`
    * Send bytes `0x30`, `0x30`, `0x0D` using
      [`proc_uart_send_byte`](tb_top_fpga.md#procedure-proc_uart_send_byte)
    * Wait 1.1 × `C_UART_READ_CMD_TIME`
    * Check UART TX is stable high: `tb_pad_o_uart_tx` remains `1` for `C_UART_READ_CMD_TIME` with
      `check_equal`

1. **Send Read Command With Invalid Stop Bit in 'R'**

    * Call [`proc_reset_dut`](tb_top_fpga.md#procedure-proc_reset_dut)
    * Wait for 100 µs
    * Set `tb_i_uart_select` to `1`
    * Manipulate `tb_i_uart_rx_manual` as follows:
     1. Send start bit (`0`), wait `C_UART_BIT_TIME`
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 0)
     1. Set to `1`, wait `C_UART_BIT_TIME` (bit 1)
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 2)
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 3)
     1. Set to `1`, wait `C_UART_BIT_TIME` (bit 4)
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 5)
     1. Set to `1`, wait `C_UART_BIT_TIME` (bit 6)
     1. Set to `0`, wait `C_UART_BIT_TIME` (bit 7)
     1. Send invalid stop bit (`0`), 1.1 × wait `C_UART_BIT_TIME`
    * Send bytes `0x30`, `0x30`, `0x0D` using
      [`proc_uart_send_byte`](tb_top_fpga.md#procedure-proc_uart_send_byte)
    * Wait 1.1 × `C_UART_READ_CMD_TIME`
    * Check UART TX is stable high: `tb_pad_o_uart_tx` remains `1` for `C_UART_READ_CMD_TIME` with
      `check_equal`

1. **Check UART Timings With Value `0x5555_5555`**

    * Call [`proc_reset_dut`](tb_top_fpga.md#procedure-proc_reset_dut)
    * Wait for 100 µs
    * Set `tb_check_uart_timings` to `1`
    * Write `0x5555_5555` to
      [`C_REG_TEST_REGISTER_1`](../../ip/regblock/doc/regblock.md#test_register_1-register) with
      [`proc_uart_write`](tb_top_fpga.md#procedure-proc_uart_write)
    * Read back using [`proc_uart_read`](tb_top_fpga.md#procedure-proc_uart_read) to start the
      timing check
    * Wait for `C_UART_READ_CMD_TIME`

1. **Send Read Commands With Invalid CR**

    * Call [`proc_reset_dut`](tb_top_fpga.md#procedure-proc_reset_dut)
    * Wait for 100 µs
    * Send bytes: `0x52`, `0x30`, `0x31`, `0x0A` (missing CR)
    * Wait `C_UART_READ_CMD_TIME`
    * Check TX remains `1` for duration

1. **Send Write Command With Invalid CR**

    * Call [`proc_reset_dut`](tb_top_fpga.md#procedure-proc_reset_dut)
    * Wait for 100 µs
    * Check default value for
      [`C_REG_TEST_REGISTER_1`](../../ip/regblock/doc/regblock.md#test_register_1-register)
    * Send bytes: `0x57`, `0x46`, `0x46`, `0x31`, `0x32`, `0x33`, `0x34`, `0x39`, `0x40`, `0x41`,
      `0x42`, `0x0A` using [`proc_uart_send_byte`](tb_top_fpga.md#procedure-proc_uart_send_byte)
    * Wait `C_UART_READ_CMD_TIME`
    * Check value in
      [`C_REG_TEST_REGISTER_1`](../../ip/regblock/doc/regblock.md#test_register_1-register) was not
      written; contents unchanged with
      [`proc_uart_check`](tb_top_fpga.md#procedure-proc_uart_check)

1. **Check UART Error Counters Under Repeated Errors**
   \- Send repeated invalid start bits and verify the start-bit error counter increments.
   \- Send repeated invalid stop bits and verify the stop-bit error counter increments.

______________________________________________________________________

## Testcase 03: `test_switches_toggling_and_led`

### Description

Validates the read-only `IOS_STATUS` register, the reset-status indication,
the reset LED behavior, and switch input decoding for all eight switches.

### Steps

1. **Check `IOS_STATUS` Register Characteristics**

    * Reset the DUT and verify the default value of
        [`C_REG_IOS_STATUS`](../../ip/regblock/doc/regblock.md#ios_status-register).
    * Verify that the register is read-only.

1. **Check Reset Status and LED Behavior**

    * Reset the DUT and verify that `reset_status` is asserted in `C_REG_IOS_STATUS`.
    * Verify that `tb_pad_o_led_0` is asserted and remains stable after reset.

1. **Toggle Input Switches and Verify Status**

    * Apply zero, one-hot, and representative multi-bit patterns to all eight switch inputs.
    * Verify that the switch bits in
        [`C_REG_IOS_STATUS`](../../ip/regblock/doc/regblock.md#ios_status-register) match the
        applied input pattern.

______________________________________________________________________

## Testcase 04: `test_spi`

### Description

Tests SPI master TX and RX registers, including SPI transfer correctness and MOSI/MISO data
verification.

### Steps

1. **Reset DUT and Check Register Default Values**

    * Call [`proc_reset_dut`](tb_top_fpga.md#procedure-proc_reset_dut)
    * Wait for 100 µs
    * Check default value of
        [`C_REG_SPI_TX_CONTROL`](../../ip/regblock/doc/regblock.md#spi_tx_control-register) using
        [`proc_uart_check_default_value`](tb_top_fpga.md#procedure-proc_uart_check_default_value)
    * Check default value of
        [`C_REG_SPI_RX_DATA`](../../ip/regblock/doc/regblock.md#spi_rx_data-register) using
        [`proc_uart_check_default_value`](tb_top_fpga.md#procedure-proc_uart_check_default_value)
    * Check register [`C_REG_SPI_RX_DATA`](../../ip/regblock/doc/regblock.md#spi_rx_data-register)
        is in read-only mode using
        [`proc_uart_check_read_only`](tb_top_fpga.md#procedure-proc_uart_check_read_only)
    * Check register
        [`C_REG_SPI_TX_CONTROL`](../../ip/regblock/doc/regblock.md#spi_tx_control-register) is in
        read-write mode using
        [`proc_uart_check_read_write`](tb_top_fpga.md#procedure-proc_uart_check_read_write).
        Readback is `0x0000_00FF`: bit 8 starts the transfer and does not stay set.
    * Pop the byte from the SPI model and check that it is `0xFF`.

1. **Testing SPI output**

    * Call [`proc_reset_dut`](tb_top_fpga.md#procedure-proc_reset_dut)
    * Wait for 100 µs
    * Send an SPI transaction with data set to `0x55` using
        [`proc_spi_check`](tb_top_fpga.md#procedure-proc_spi_check)
    * Send an SPI transaction with data set to `0xAB` using
        [`proc_spi_check`](tb_top_fpga.md#procedure-proc_spi_check)
    * Send an SPI transaction with data set to `0x1E` using
        [`proc_spi_check`](tb_top_fpga.md#procedure-proc_spi_check)

1. **Testing SPI timings**

    * Set `tb_check_spi_timings` to 1
    * Wait for 2 × `C_CLK_PERIOD`
    * Set `tb_check_spi_timings` to 0
    * Send an SPI transaction with data set to `0x55` using
        [`proc_spi_write`](tb_top_fpga.md#procedure-proc_spi_write)
    * Wait for 2 × `C_SPI_TRANSACTION_TIME` (time longer than the response)
    * Set `tb_check_spi_timings` to 1
    * Wait for 2 × `C_CLK_PERIOD`
    * Set `tb_check_spi_timings` to 0
    * Send an SPI transaction with data set to `0xAB` using
        [`proc_spi_write`](tb_top_fpga.md#procedure-proc_spi_write)
    * Wait for 2 × `C_SPI_TRANSACTION_TIME` (time longer than the response)

______________________________________________________________________

## Testcase 05: `test_vga`

### Description

Tests the VGA color-control register, RGB output mapping, and horizontal and vertical
synchronization timings.

### Steps

1. Reset the DUT and verify that `C_REG_VGA_COLOR_CONTROL` has its default value and supports
    read-write access.
1. Write and read back `0xABC`, `0xF00`, `0x0F0`, and `0xF0F` through the UART register interface.
1. Verify RGB outputs with `C_VGA_VECTOR_TEST_1`, `C_VGA_VECTOR_TEST_2`, and `C_VGA_VECTOR_TEST_3`.
1. Enable horizontal timing checks for at least two complete lines.
1. Enable vertical timing checks for at least two complete frames.

______________________________________________________________________

## Testcase 06: `test_bad_addr_alarm`

### Description

Tests the bad address counter and verifies that it can trigger a reset at or above the configured
limit when `bad_address_rst_req_en` is set.

### Steps

1. Reset the DUT and verify the default values of
    [`C_REG_BAD_ADDRESS_COUNTER`](../../ip/regblock/doc/regblock.md#bad_address_counter-register)
    and
    [`C_REG_BAD_ADDRESS_RESET_CONFIG`](../../ip/regblock/doc/regblock.md#bad_address_reset_config-register).
1. Verify that the counter is read-only and the reset configuration register is read-write.
1. With reset generation disabled, perform invalid accesses and verify that the counter increments
    without resetting the test register. To check it, write `0x1234_ABCD` to
    [`C_REG_TEST_REGISTER_1`](../../ip/regblock/doc/regblock.md#test_register_1-register) and
    verify that the value remains unchanged after 25 invalid reads (the default limit plus five).
1. Enable reset generation with the count already above the default limit. Verify that the
    test register returns to its reset value.
1. Reset the DUT and enable reset generation before the invalid accesses. At a limit of 20,
    issue 19 invalid reads and one invalid write, then verify the test register resets.
1. Repeat with a custom limit of four: issue three invalid reads and one invalid write,
    then verify the test register resets.
