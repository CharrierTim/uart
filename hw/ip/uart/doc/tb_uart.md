# UART Testcase Descriptions

The standalone UART testbenches cover [UART RX](uart_rx.md) and [UART TX](uart_tx.md). For
command handling through the [UART AXI-Lite bridge](uart_axi_lite_bridge.md), see the
[FPGA UART robustness testcase](../../../dv/doc/testcases_top_fpga.md#testcase-02-test_uart_robustness).

______________________________________________________________________

## Testcase 01: `test_uart_decode`

### Description

Checks that the `tb_uart_rx` bench decodes bytes sent by both the UART model and the manually
driven serial input.

### Steps

1. **Reset the DUT**

    * Call `proc_reset_dut` and wait for 10 µs.

1. **Send Bytes Using the UART Model**

    * Send each byte from `0x00` through `0xFF` with `proc_uart_send_and_check`.
    * Repeat with `G_RANDOM_ITERATIONS` random bytes. After each transmission, verify that
        `tb_o_byte` matches the sent value.

1. **Send Bytes Using the Manual Input**

    * Send `G_RANDOM_ITERATIONS` random bytes with `proc_uart_send_byte` on
        `tb_pad_i_uart_rx_manual` and compare `tb_o_byte` with each sent value.

______________________________________________________________________

## Testcase 02: `test_uart_robustness`

### Description

Checks in `tb_uart_rx` that malformed start and stop bits leave the receive outputs unchanged
and that valid bytes can still be decoded afterward.

### Steps

1. **Send a Frame With a Short Start Bit**

    * Reset the DUT, wait for 100 µs, and select the manually driven UART input.
    * Drive the start bit low for 0.25 × `C_BIT_TIME` and high for the remaining
        0.75 × `C_BIT_TIME`. Then send eight zero data bits and a high stop bit.
    * Check that `tb_o_byte` and `tb_o_byte_valid` stayed stable for the preceding
        `C_UART_TRANSACTION_TIME`.
    * Send `0x01` and `0x02` with valid framing and check each decoded byte.

1. **Send a Frame With an Invalid Stop Bit**

    * Reset the DUT, wait for 10 µs, and select the manual input.
    * Drive a start bit and the bench's eight-bit data pattern. Hold the stop bit low for
        two bit times before returning the line high.
    * Check that both receive outputs stayed stable for the preceding
        `C_UART_TRANSACTION_TIME`. Wait one transaction time, then send `0x01` and `0x02`
        again and check each decoded byte.

______________________________________________________________________

## Testcase 03: `test_push_and_pop`

### Description

Checks in `tb_uart_tx` that the UART receiver model decodes the bytes transmitted by the DUT.

### Steps

1. **Reset the DUT**

    * Call `proc_reset_dut` and wait for 10 µs.

1. **Transmit and Compare Bytes**

    * Call `proc_uart_check` for each byte from `0x00` through `0xFF`, then repeat
        `G_RANDOM_ITERATIONS` times with the random-data stimulus.
    * For each byte, wait for `tb_o_done` to rise, pop the decoded byte from the receiver model,
        and compare it with the submitted value.

______________________________________________________________________

## Testcase 04: `test_uart_tx_timings`

### Description

Checks the width of the start bit and the next six bit intervals for an alternating data pattern
in `tb_uart_tx`.

### Steps

1. **Reset the DUT**

    * Call `proc_reset_dut` and wait for 10 µs.

1. **Transmit `0x55` and Measure the Output**

    * Submit `0x55` with `proc_uart_write`, pulse `tb_check_uart_tx_timings`, and wait one
        transaction time.
    * Starting at the falling edge of the start bit, measure the next seven intervals between
        transitions on `tb_o_uart_tx`. Check each against `C_BIT_TIME` with 1% tolerance and
        check their total against seven bit times with the same relative tolerance.
