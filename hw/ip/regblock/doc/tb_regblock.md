# Regblock Testcase Descriptions

______________________________________________________________________

## Testcase 01: `test_regblock_axil_lite_if`

### Description

Checks the AXI Lite interface of the [regblock module](regblock.md).

### Steps

1. **Reset the DUT**

    * Call [`proc_reset_dut`](#procedure-proc_reset_dut)
    * Wait for 10 µs

1. **Check Default Register Values**

    * For each register:
        * [`C_REG_GIT_HASH`](regblock.md#git_hash-register)
        * [`C_REG_GIT_STATUS`](regblock.md#git_status-register)
        * [`C_REG_FPGA_ID`](regblock.md#fpga_id-register)
        * [`C_REG_SPI_TX_CONTROL`](regblock.md#spi_tx_control-register)
        * [`C_REG_SPI_RX_DATA`](regblock.md#spi_rx_data-register)
        * [`C_REG_VGA_COLOR_CONTROL`](regblock.md#vga_color_control-register)
        * [`C_REG_BAD_ADDRESS_COUNTER`](regblock.md#bad_address_counter-register)
        * [`C_REG_BAD_ADDRESS_RESET_CONFIG`](regblock.md#bad_address_reset_config-register)
        * [`C_REG_START_BIT_ERROR_COUNTER`](regblock.md#uart_start_bit_error_counter-register)
        * [`C_REG_STOP_BIT_ERROR_COUNTER`](regblock.md#uart_stop_bit_error_counter-register)
        * [`C_REG_TEST_REGISTER_1`](regblock.md#test_register_1-register)
        * [`C_REG_TEST_REGISTER_2`](regblock.md#test_register_2-register)

    Call [`proc_axi_lite_check_default_value`](#procedure-proc_axi_lite_check_default_value)
    and verify value after reset.

1. **Verify Read-Only Registers**

    * For each read-only register:
        * [`C_REG_GIT_HASH`](regblock.md#git_hash-register)
        * [`C_REG_GIT_STATUS`](regblock.md#git_status-register)
        * [`C_REG_FPGA_ID`](regblock.md#fpga_id-register)
        * [`C_REG_SPI_RX_DATA`](regblock.md#spi_rx_data-register)
        * [`C_REG_IOS_STATUS`](regblock.md#ios_status-register)
        * [`C_REG_BAD_ADDRESS_COUNTER`](regblock.md#bad_address_counter-register)
        * [`C_REG_START_BIT_ERROR_COUNTER`](regblock.md#uart_start_bit_error_counter-register)
        * [`C_REG_STOP_BIT_ERROR_COUNTER`](regblock.md#uart_stop_bit_error_counter-register)

    Call [`proc_axi_lite_check_read_only`](#procedure-proc_axi_lite_check_read_only)
    and verify that write attempts do not change the value.

1. **Verify Read-Write Registers**

    * Call [`proc_reset_dut`](#procedure-proc_reset_dut)
    * Wait for 10 µs
    * For each read-write register:
        * [`C_REG_SPI_TX_CONTROL`](regblock.md#spi_tx_control-register)
        * [`C_REG_VGA_COLOR_CONTROL`](regblock.md#vga_color_control-register)
        * [`C_REG_BAD_ADDRESS_RESET_CONFIG`](regblock.md#bad_address_reset_config-register)
        * [`C_REG_TEST_REGISTER_1`](regblock.md#test_register_1-register)
        * [`C_REG_TEST_REGISTER_2`](regblock.md#test_register_2-register)

    Call [`proc_axi_lite_check_read_write`](#procedure-proc_axi_lite_check_read_write)
    and verify that write attempts change the value as expected.

1. **Write and Verify Specific Register Values**

    * Write `0x0000_0100` to [`C_REG_SPI_TX_CONTROL`](regblock.md#spi_tx_control-register) with
        [`proc_axi_lite_write`](#procedure-proc_axi_lite_write)
    * Verify readback is `0x0000_0000` with [`proc_axi_lite_check`](#procedure-proc_axi_lite_check);
        bit 8 is a pulse bit.
    * Write `0x0000_00FF` to [`C_REG_SPI_TX_CONTROL`](regblock.md#spi_tx_control-register) with
        [`proc_axi_lite_write`](#procedure-proc_axi_lite_write)
    * Read back and verify value with is equal to `0x0000_00FF`
        [`proc_axi_lite_check`](#procedure-proc_axi_lite_check).
    * Write `0x0000_0156` to
        [`C_REG_BAD_ADDRESS_RESET_CONFIG`](regblock.md#bad_address_reset_config-register) with
        [`proc_axi_lite_write`](#procedure-proc_axi_lite_write)
    * Read back and verify value with is equal to `0x0000_0156`
        [`proc_axi_lite_check`](#procedure-proc_axi_lite_check).
    * Write `0x0000_00AE` to
        [`C_REG_BAD_ADDRESS_RESET_CONFIG`](regblock.md#bad_address_reset_config-register) with
        [`proc_axi_lite_write`](#procedure-proc_axi_lite_write)
    * Read back and verify value with is equal to `0x0000_00AE`
        [`proc_axi_lite_check`](#procedure-proc_axi_lite_check).

______________________________________________________________________

## Testcase 02: `test_regblock_hw_if`

### Description

Checks reset values on the register block's hardware interface outputs.

### Steps

1. **Reset the DUT**

    * Call [`proc_reset_dut`](#procedure-proc_reset_dut) and wait for 10 µs.

1. **Check Hardware Output Defaults**

    * Check the SPI transmit byte and VGA RGB fields against their reset values.
    * Check that `ios_status.reset_status` is `1`.
    * Check the bad-address count, maximum count, and reset-request enable against their defaults.
    * Check the UART start- and stop-bit error counters against their defaults.

______________________________________________________________________

## Testcase 03: `test_regblock_bad_addr`

### Description

Checks AXI-Lite error responses and counter increments for unmapped addresses.

### Steps

1. **Reset the DUT**

    * Call [`proc_reset_dut`](#procedure-proc_reset_dut), wait for 10 µs, and check that
        [`BAD_ADDRESS_COUNTER`](regblock.md#bad_address_counter-register) is zero.

1. **Read and Write Fixed Invalid Addresses**

    * Read `0x7C` and `0x40` with
        [`proc_axi_lite_read_bad_addr`](#procedure-proc_axi_lite_read_bad_addr). Check that
        each read returns `SLVERR` and zero data, then verify the counter is `2`.
    * Write to the same addresses with
        [`proc_axi_lite_write_bad_addr`](#procedure-proc_axi_lite_write_bad_addr). Check
        that each write returns `SLVERR`, then verify the counter is `4`.

1. **Repeat With Random Invalid Accesses**

    * Reset the DUT and wait for 10 µs.
    * Perform `G_RANDOM_ITERATIONS` randomly selected reads or writes at addresses from `0x2C`
        through `0xF4` using the same helpers. Wait 100 ns after each access.
    * Verify that the counter equals `G_RANDOM_ITERATIONS`.

______________________________________________________________________

## Testcase 04: `test_regblock_random_rw`

### Description

Checks AXI-Lite write and readback with random data on the two test registers.

### Steps

1. **Reset the DUT**

    * Call [`proc_reset_dut`](#procedure-proc_reset_dut) and wait for 10 µs.

1. **Write and Read Back Random Values**

    * For each of `G_RANDOM_ITERATIONS`, choose a random 32-bit value and randomly select
        [`TEST_REGISTER_1`](regblock.md#test_register_1-register) or
        [`TEST_REGISTER_2`](regblock.md#test_register_2-register).
    * Write the value with [`proc_axi_lite_write`](#procedure-proc_axi_lite_write) and verify
        it with [`proc_axi_lite_check`](#procedure-proc_axi_lite_check).

______________________________________________________________________

## Testcase 05: `test_regblock_write_byte_enable`

### Description

Checks that an AXI-Lite write changes only the bytes selected by the byte-enable mask.

### Steps

1. **Enable Only the Least Significant Byte**

    * Call [`proc_reset_dut`](#procedure-proc_reset_dut) and wait for 10 µs.
    * Write the complement of the reset value to
        [`TEST_REGISTER_1`](regblock.md#test_register_1-register) with byte enable `0001`.
    * Verify that bits `[7:0]` changed and the other bytes retained their reset values.

1. **Enable Two Nonadjacent Bytes**

    * Reset the DUT again and wait for 10 µs.
    * Repeat the write with byte enable `1010`. Verify that only bits `[31:24]` and `[15:8]`
        changed.

______________________________________________________________________

## Testcase 06: `test_regblock_uart_counter_registers`

### Description

Checks that the UART start- and stop-bit error counter registers reflect increment requests
on the hardware interface.

### Steps

1. **Check Reset Defaults**

    * Call [`proc_reset_dut`](#procedure-proc_reset_dut) and wait for 10 µs.
    * Check the defaults of
        [`UART_START_BIT_ERROR_COUNTER`](regblock.md#uart_start_bit_error_counter-register) and
        [`UART_STOP_BIT_ERROR_COUNTER`](regblock.md#uart_stop_bit_error_counter-register).

1. **Increment and Read Back the Counters**

    * Assert the start-bit counter increment input for five clock cycles. Read back through
        AXI-Lite and verify the count is `5`.
    * Assert the stop-bit counter increment input for 34 clock cycles. Read back through
        AXI-Lite and verify the count is `34` (`0x22`).

______________________________________________________________________

## Procedures

### Procedure `proc_reset_dut`

#### Description

This procedure puts all the testbench signals into a known state.

#### Parameters

| Parameter        | Type       | Default | Description                    |
| ---------------- | ---------- | ------- | ------------------------------ |
| `c_clock_cycles` | `positive` | 50      | Number of clock cycles to wait |

#### Steps

1. **Reset the DUT by Setting Input State to All Zeros**

    * Set `tb_arst_h` to `1`
    * Set `tb_s_axil_awprot` to `0`
    * Set `tb_s_axil_arprot` to `0`
    * Set the following DUT input signals to their default values:
        * `tb_hwif_in.GIT_HASH.hash.next_q` to `C_REG_GIT_HASH.data`
        * `tb_hwif_in.GIT_STATUS.status.next_q` to `C_REG_GIT_STATUS.data(0)`
        * `tb_hwif_in.FPGA_ID.id.next_q` to `C_REG_FPGA_ID.data`
        * `tb_hwif_in.SPI_RX_DATA.rx_data.next_q` to `C_REG_SPI_RX_DATA.data(15 downto 8)`
        * `tb_hwif_in.IOS_STATUS.switch_0.next_q` to `C_REG_IOS_STATUS.data(0)`
        * `tb_hwif_in.IOS_STATUS.switch_1.next_q` to `C_REG_IOS_STATUS.data(1)`
        * `tb_hwif_in.IOS_STATUS.switch_2.next_q` to `C_REG_IOS_STATUS.data(2)`
        * `tb_hwif_in.IOS_STATUS.switch_3.next_q` to `C_REG_IOS_STATUS.data(3)`
        * `tb_hwif_in.IOS_STATUS.switch_4.next_q` to `C_REG_IOS_STATUS.data(4)`
        * `tb_hwif_in.IOS_STATUS.switch_5.next_q` to `C_REG_IOS_STATUS.data(5)`
        * `tb_hwif_in.IOS_STATUS.switch_6.next_q` to `C_REG_IOS_STATUS.data(6)`
        * `tb_hwif_in.IOS_STATUS.switch_7.next_q` to `C_REG_IOS_STATUS.data(7)`
        * `tb_hwif_in.IOS_STATUS.reset_status.next_q` to `'1'`
        * Set the UART error counters increment signals (`incr`) to `'0'`

1. **Wait for the Specified Number of Clock Cycles**

    * Wait for `c_clock_cycles * C_CLK_PERIOD`

1. **De-assert Reset**

    * Set `tb_arst_h` to `0`

1. **Wait for the DUT to Settle**

    * Wait for 5 ns

______________________________________________________________________

### Procedure `proc_axi_lite_check`

#### Description

This procedure checks if the value read from a specified AXI-Lite register matches the expected
value and response.

#### Parameters

| Parameter        | Type                                            | Default         | Description                                                      |
| ---------------- | ----------------------------------------------- | --------------- | ---------------------------------------------------------------- |
| `reg`            | [`t_reg`](../../../dv/doc/tb_top_fpga.md#t_reg) | -               | The register to read from                                        |
| `expected_data`  | `std_logic_vector`                              | -               | The expected data value to be returned when reading the register |
| `expected_rresp` | `axi_resp_t`                                    | `axi_resp_okay` | The expected response when reading the register                  |
| `msg`            | `string`                                        | `""`            | A message to display if the check fails                          |

#### Steps

1. **Read the Value from the Specified Register**

    * Call Vunit `read_axi_lite` with
      the specified register address and expected response.

1. **Check if the Read Value Matches the Expected Value**

    * If the read value does not match the expected value, display the specified message
      or a default message indicating a value mismatch for the register.

1. **Check if the Read Response Matches the Expected Response**

    * If the read response does not match the expected response, display a message
      indicating a response mismatch for the register.

______________________________________________________________________

### Procedure `proc_axi_lite_write`

#### Description

This procedure writes data to a specified AXI-Lite register, using the given byte enables and
checking the write response.

#### Parameters

| Parameter        | Type                                            | Default               | Description                      |
| ---------------- | ----------------------------------------------- | --------------------- | -------------------------------- |
| `reg`            | [`t_reg`](../../../dv/doc/tb_top_fpga.md#t_reg) | -                     | The register to write to         |
| `data`           | `std_logic_vector`                              | -                     | The data to write                |
| `expected_bresp` | `axi_resp_t`                                    | `axi_resp_okay`       | The expected write response      |
| `byte_enable`    | `std_logic_vector`                              | All bits set to `'1'` | Byte lanes enabled for the write |

#### Steps

1. **Write Data to the Specified Register**

    * Call VUnit `write_axi_lite` with the register address,
      data, expected write response, and byte enables.

1. **Wait for the Write Response Valid**

    * Wait until a rising clock edge where the write response is valid.

______________________________________________________________________

### Procedure `proc_axi_lite_check_default_value`

#### Description

This procedure checks that a register contains its reset value and returns an OKAY read response.

#### Parameters

| Parameter | Type                                            | Default | Description           |
| --------- | ----------------------------------------------- | ------- | --------------------- |
| `reg`     | [`t_reg`](../../../dv/doc/tb_top_fpga.md#t_reg) | -       | The register to check |

#### Steps

1. **Read the Register Value**
    * Call [`proc_axi_lite_check`](#procedure-proc_axi_lite_check) with `reg.data` as the expected
        value and `axi_resp_okay` as the expected response.

______________________________________________________________________

### Procedure `proc_axi_lite_check_read_only`

#### Description

This procedure verifies that writing to a read-only register does not change its value. The write is
expected to return an OKAY response.

#### Parameters

| Parameter | Type                                            | Default | Description           |
| --------- | ----------------------------------------------- | ------- | --------------------- |
| `reg`     | [`t_reg`](../../../dv/doc/tb_top_fpga.md#t_reg) | -       | The register to check |

#### Steps

1. **Write the bitwise inverse of the register's reset value to the register**

    * Call [`proc_axi_lite_write`](#procedure-proc_axi_lite_write) with `not reg.data` as the data
        to write and `axi_resp_okay` as the expected response.

1. **Read the Register Value**

    * Call [`proc_axi_lite_check`](#procedure-proc_axi_lite_check) and check that the register
        value remains unchanged, expecting `reg.data` as the expected value and `axi_resp_okay` as
        the expected response.

______________________________________________________________________

### Procedure `proc_axi_lite_check_read_write`

#### Description

This procedure verifies that a read-write register accepts a write and returns the written value.

#### Parameters

| Parameter | Type                                            | Default | Description           |
| --------- | ----------------------------------------------- | ------- | --------------------- |
| `reg`     | [`t_reg`](../../../dv/doc/tb_top_fpga.md#t_reg) | -       | The register to check |

#### Steps

1. **Wait for a rising clock edge.**

1. **Write the bitwise inverse of the register's reset value to the register**

    * Call [`proc_axi_lite_write`](#procedure-proc_axi_lite_write) with
        `(not reg.data) and reg.writable_bits_mask` as the data to write and `axi_resp_okay` as the
        expected response.

1. **Read the Register Value**

    * Call [`proc_axi_lite_check`](#procedure-proc_axi_lite_check) and check that the register
        value matches `(not reg.data) and reg.writable_bits_mask`, expecting `axi_resp_okay` as the
        expected response.

______________________________________________________________________

### Procedure `proc_axi_lite_read_bad_addr`

#### Description

This procedure verifies that reading from an invalid AXI-Lite address returns a SLVERR response and
the expected data.

#### Parameters

| Parameter       | Type               | Default          | Description                      |
| --------------- | ------------------ | ---------------- | -------------------------------- |
| `addr`          | `std_logic_vector` | -                | The invalid address to read from |
| `expected_data` | `std_logic_vector` | `32x"0000_0000"` | The expected read data           |

#### Steps

<!-- -- =============================================================================================================
-- proc_axi_lite_read_bad_addr
--
-- Description: This procedure checks if reading from an invalid AXI-Lite address returns the expected error
--              response.
--
-- Parameters:
--   addr           : unsigned         - The invalid address to read from.
--   expected_data  : unsigned         - The expected data value to be returned (0x0 for invalid addresses)
--   id             : std_logic_vector - The ID to use for the read transaction (optional, default is "X").
--   ar_valid_delay : time             - The delay before asserting ARVALID     (optional, default is 0 ns).
--   r_ready_delay  : time             - The delay before asserting RREADY      (optional, default is 0 ns).
--
-- Examples:
--   proc_axi_lite_read_bad_addr(x"1E");
--   proc_axi_lite_read_bad_addr(x"1F", x"DEAD_BEEF", "X", 0 ns, 0 ns);
-- =============================================================================================================

procedure proc_axi_lite_read_bad_addr (
    addr          : std_logic_vector(REGBLOCK_MIN_ADDR_WIDTH - 1 downto 0);
    expected_data : std_logic_vector(REGBLOCK_DATA_WIDTH - 1 downto 0) := 32x"0000_0000"
) is
    variable v_returned_data : std_logic_vector(tb_s_axil_rdata'range);
begin

    info("");
    info("Checking read from invalid AXI-Lite address 0x" & to_hstring(addr));

    wait until rising_edge(tb_clk);

    read_axi_lite(
        net            => net,
        bus_handle     => C_BUS_HANDLE,
        address        => addr,
        expected_rresp => axi_resp_slverr,
        data           => v_returned_data);

    check_equal(
        v_returned_data,
        std_logic_vector(expected_data),
        "Data mismatch when reading from invalid address 0x" & to_hstring(addr));

end procedure proc_axi_lite_read_bad_addr; -->

1. **Wait for a rising clock edge.**

1. **Read from the specified invalid address**

    * Call VUnit `read_axi_lite` with the specified address
      and `axi_resp_slverr` as the expected response.

1. **Check if the returned data matches the expected data**

    * If the returned data does not match the expected data, display a message indicating a data
        mismatch for the invalid address.

______________________________________________________________________

### Procedure `proc_axi_lite_write_bad_addr`

#### Description

This procedure verifies that writing to an invalid AXI-Lite address returns a SLVERR response.

#### Parameters

| Parameter | Type               | Default          | Description                     |
| --------- | ------------------ | ---------------- | ------------------------------- |
| `addr`    | `std_logic_vector` | -                | The invalid address to write to |
| `data`    | `std_logic_vector` | `32x"ABCD_1234"` | The data to write               |

#### Steps

<!-- -- =============================================================================================================
-- proc_axi_lite_write_bad_addr
--
-- Description: This procedure checks if writing to an invalid AXI-Lite address returns the expected error
--              response.
--
-- Parameters:
--   addr            : unsigned         - The invalid address to write to.
--   data            : unsigned         - The data value to write (optional, default is 0xABCD_1234).
--
-- Examples:
--   proc_axi_lite_write_bad_addr(x"1F");
--   proc_axi_lite_write_bad_addr(x"1F", x"DEAD_BEEF", "1111", "X", 0 ns, 0 ns, 0 ns);
-- =================================================================================================

procedure proc_axi_lite_write_bad_addr (
    addr : std_logic_vector(REGBLOCK_MIN_ADDR_WIDTH - 1 downto 0);
    data : std_logic_vector(REGBLOCK_DATA_WIDTH - 1 downto 0) := 32x"ABCD_1234"
) is
begin

    info("");
    info("Checking write to invalid AXI-Lite address 0x" & to_hstring(addr));

    wait until rising_edge(tb_clk);

    write_axi_lite(
        net            => net,
        bus_handle     => C_BUS_HANDLE,
        address        => addr,
        data           => data,
        expected_bresp => axi_resp_slverr);

    wait until rising_edge(tb_clk) and tb_s_axil_bvalid = '1';

    check_equal(
        tb_s_axil_bresp,
        axi_resp_slverr,
        "Response mismatch when writing to invalid address 0x" & to_hstring(addr) &
        " - Got AXI response `" & to_string(tb_s_axil_bresp) & "` expected SLVERR(0b10)");

end procedure proc_axi_lite_write_bad_addr; -->

1. **Wait for a rising clock edge.**

1. **Write to the specified invalid address**

    * Call VUnit `write_axi_lite` with the specified address,
      data, and `axi_resp_slverr` as the expected response.

1. Wait for a rising clock edge.

1. Call VUnit `write_axi_lite` with `axi_resp_slverr` as the
   expected response.

1. Wait until the write response is valid and verify that it is `axi_resp_slverr`.
