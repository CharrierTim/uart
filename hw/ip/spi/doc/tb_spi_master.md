# SPI Master Testcase Descriptions

The [SPI master](spi_master.md) testbench, `tb_spi_master`, runs each testcase in all four SPI
modes, with both values of `G_CLK_POLARITY` and `G_CLK_PHASE`.

______________________________________________________________________

## Testcase 01: `test_push_and_pop`

### Description

Checks that the SPI master and the slave model receive the expected data on MISO and MOSI.

### Steps

1. **Reset the DUT**

    * Call `proc_reset_dut` and wait for 10 µs.

1. **Check Each Byte Value**

    * Call `proc_spi_check` for each byte from `0x00` through `0xFF`.
    * For each transaction, pop the byte received by the slave model and compare it with the
        transmitted byte. Also check that `tb_o_rx_data` matches the expected byte.

1. **Check Random Data**

    * Repeat the transaction checks `G_RANDOM_ITERATIONS` times with the random-data stimulus.

______________________________________________________________________

## Testcase 02: `test_spi_timings`

### Description

Checks the period of the SPI serial clock during a transfer.

### Steps

1. **Reset the DUT**

    * Call `proc_reset_dut` and wait for 10 µs.

1. **Measure SCLK for Two Transfers**

    * Enable the timing monitor before sending `0x55` with `proc_spi_write`. Wait for
        `C_SPI_TRANSACTION_TIME`, then enable the monitor again and repeat for `0xAB`.
    * For each transfer, select the SCLK edge according to the configured mode and capture eight
        edges. Check each of the seven periods against `C_BIT_TIME` with 1% tolerance, and check
        the total against seven periods with the same relative tolerance.

______________________________________________________________________

## Testcase 03: `test_spi_configuration`

### Description

Checks the configured idle clock polarity and verifies that the data outputs remain stable
after a completed transfer.

### Steps

1. **Check Idle Clock Polarity**

    * Reset the DUT, wait for 10 µs, and verify that `tb_o_sclk` equals `G_CLK_POLARITY`.

1. **Check Output Stability After a Transfer**

    * Reset the DUT again, wait for 10 µs, and apply `0x6E` with a one-clock pulse on
        `tb_i_tx_data_valid`.
    * Wait for three transaction times, then check that `tb_o_mosi` and `tb_o_rx_data` have
        remained stable for the preceding two transaction times.
