-- =====================================================================================================================
--  MIT License
--
--  Copyright (c) 2026 Timothee Charrier
--
--  Permission is hereby granted, free of charge, to any person obtaining a copy
--  of this software and associated documentation files (the "Software"), to deal
--  in the Software without restriction, including without limitation the rights
--  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
--  copies of the Software, and to permit persons to whom the Software is
--  furnished to do so, subject to the following conditions:
--
--  The above copyright notice and this permission notice shall be included in all
--  copies or substantial portions of the Software.
--
--  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
--  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
--  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
--  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
--  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
--  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
--  SOFTWARE.
-- =====================================================================================================================
-- @project uart
-- @file    top_fpga.vhd
-- @version 2.3
-- @brief   Top-Level Testbench
-- @author  Timothee Charrier
-- =====================================================================================================================
-- REVISION HISTORY
--
-- Version  Date        Author              Description
-- -------  ----------  ------------------  ----------------------------------------------------------------------------
-- 1.0      01/12/2025  Timothee Charrier   Initial release
-- 1.1      12/10/2025  Timothee Charrier   Update UART_MODEL interface names
-- 2.0      12/01/2026  Timothee Charrier   Convert reset signal from active-low to active-high. Add VGA horizontal and
--                                          vertical timings test
-- 2.1      17/04/2026  Timothee Charrier   Add VGA test vectors and procedure to check VGA outputs
-- 2.2      23/05/2026  Timothee Charrier   Major refactor with:
--                                              - Update register (now SystemDL-generated) definitions to 32 bits
--                                              - Update LED functionality to bad address indicator
--                                              - Fix proc_vga_check_outputs to correctly sample VGA outputs during
--                                                active video time and avoid sampling during blanking intervals
-- 2.3      29/07/2026  Timothee Charrier   Add common package for register map
--          26/09/2026                      Add `test_bad_addr_alarm` and update `test_switches_toggling`
-- =====================================================================================================================

library ieee;
    use ieee.std_logic_1164.all;
    use ieee.numeric_std.all;

library lib_rtl;
library lib_bench;
    use lib_bench.spi_pkg.all;
    use lib_bench.tb_common_pkg.all;
    use lib_bench.tb_reg_map_pkg.all;
    use lib_bench.tb_top_fpga_pkg.all;

library vunit_lib;
    context vunit_lib.vunit_context;
    context vunit_lib.com_context;
    use vunit_lib.stream_slave_pkg.all;

-- =====================================================================================================================
-- ENTITY
-- =====================================================================================================================

entity TB_TOP_FPGA is
    generic (
        RUNNER_CFG : string
    );
end entity TB_TOP_FPGA;

-- =====================================================================================================================
-- ARCHITECTURE
-- =====================================================================================================================

architecture TB_TOP_FPGA_ARCH of TB_TOP_FPGA is

    -- =================================================================================================================
    -- SIGNALS
    -- =================================================================================================================

    -- DUT signals
    signal tb_pad_i_clk           : std_logic;
    signal tb_pad_i_arst_p        : std_logic;
    signal tb_pad_i_uart_rx       : std_logic;
    signal tb_pad_o_uart_tx       : std_logic;
    signal tb_pad_o_sclk          : std_logic;
    signal tb_pad_o_mosi          : std_logic;
    signal tb_pad_i_miso          : std_logic;
    signal tb_pad_o_cs_n          : std_logic;
    signal tb_pad_i_switch        : std_logic_vector(8 - 1 downto 0);
    signal tb_pad_o_led_0         : std_logic;

    signal tb_pad_o_vga_hsync     : std_logic;
    signal tb_pad_o_vga_vsync     : std_logic;
    signal tb_pad_o_vga_red       : std_logic_vector(4 - 1 downto 0);
    signal tb_pad_o_vga_green     : std_logic_vector(4 - 1 downto 0);
    signal tb_pad_o_vga_blue      : std_logic_vector(4 - 1 downto 0);

    -- UART model
    signal tb_i_uart_rx_manual    : std_logic;
    signal tb_i_uart_rx           : std_logic;
    signal tb_i_uart_select       : std_logic;
    signal tb_i_read_addr         : std_logic_vector( 8 - 1 downto 0);
    signal tb_i_read_addr_valid   : std_logic;
    signal tb_o_read_data         : std_logic_vector(32 - 1 downto 0);
    signal tb_o_read_data_valid   : std_logic;
    signal tb_i_write_address     : std_logic_vector( 8 - 1 downto 0);
    signal tb_i_write_data        : std_logic_vector(32 - 1 downto 0);
    signal tb_i_write_valid       : std_logic;

    -- UART timing verification
    signal tb_check_uart_timings  : std_logic;

    -- SPI timing verification
    signal tb_check_spi_timings   : std_logic;

    -- VGA timings verification
    signal tb_check_hsync_timings : std_logic;
    signal tb_check_vsync_timings : std_logic;

begin

    -- =================================================================================================================
    -- DUT
    -- =================================================================================================================

    dut : entity lib_rtl.top_fpga
        generic map (
            G_GIT_ID     => C_GIT_ID,
            G_GIT_STATUS => C_GIT_STATUS,
            G_FPGA_ID    => C_FPGA_ID
        )
        port map (
            PAD_I_CLK       => tb_pad_i_clk,
            PAD_I_ARST_P    => tb_pad_i_arst_p,
            PAD_I_UART_RX   => tb_i_uart_rx,
            PAD_O_UART_TX   => tb_pad_o_uart_tx,
            PAD_O_SCLK      => tb_pad_o_sclk,
            PAD_O_MOSI      => tb_pad_o_mosi,
            PAD_I_MISO      => tb_pad_i_miso,
            PAD_O_CS_N      => tb_pad_o_cs_n,
            PAD_I_SWITCH_0  => tb_pad_i_switch(0),
            PAD_I_SWITCH_1  => tb_pad_i_switch(1),
            PAD_I_SWITCH_2  => tb_pad_i_switch(2),
            PAD_I_SWITCH_3  => tb_pad_i_switch(3),
            PAD_I_SWITCH_4  => tb_pad_i_switch(4),
            PAD_I_SWITCH_5  => tb_pad_i_switch(5),
            PAD_I_SWITCH_6  => tb_pad_i_switch(6),
            PAD_I_SWITCH_7  => tb_pad_i_switch(7),
            PAD_O_VGA_HSYNC => tb_pad_o_vga_hsync,
            PAD_O_VGA_VSYNC => tb_pad_o_vga_vsync,
            PAD_O_VGA_RED   => tb_pad_o_vga_red,
            PAD_O_VGA_GREEN => tb_pad_o_vga_green,
            PAD_O_VGA_BLUE  => tb_pad_o_vga_blue,
            PAD_O_LED_0     => tb_pad_o_led_0
        );

    -- =================================================================================================================
    -- UART MODEL
    -- =================================================================================================================

    inst_uart_model : entity lib_bench.uart_model
        generic map (
            G_BAUD_RATE_BPS => C_UART_BAUD_RATE_BPS
        )
        port map (
            I_UART_RX         => tb_pad_o_uart_tx,
            O_UART_TX         => tb_pad_i_uart_rx,
            I_READ_ADDR       => tb_i_read_addr,
            I_READ_ADDR_VALID => tb_i_read_addr_valid,
            O_READ_DATA       => tb_o_read_data,
            O_READ_DATA_VALID => tb_o_read_data_valid,
            I_WRITE_ADDRESS   => tb_i_write_address,
            I_WRITE_DATA      => tb_i_write_data,
            I_WRITE_VALID     => tb_i_write_valid
        );

    -- Select between manual RX input and model RX input
    tb_i_uart_rx <= tb_i_uart_rx_manual when tb_i_uart_select = '1' else
                    tb_pad_i_uart_rx;

    -- =================================================================================================================
    -- SPI slave model
    -- =================================================================================================================

    inst_spi_slave_model : entity lib_bench.spi_slave_model
        generic map (
            SPI => C_SLAVE_SPI
        )
        port map (
            sclk => tb_pad_o_sclk,
            ss_n => tb_pad_o_cs_n,
            mosi => tb_pad_o_mosi,
            miso => tb_pad_i_miso
        );

    -- =================================================================================================================
    -- CLK GENERATION
    -- =================================================================================================================

    p_clock_gen : process is
    begin
        tb_pad_i_clk <= '0';

        l_clock_gen : loop
            wait for C_CLK_PERIOD / 2;
            tb_pad_i_clk <= '1';
            wait for C_CLK_PERIOD / 2;
            tb_pad_i_clk <= '0';
        end loop l_clock_gen;

    end process p_clock_gen;

    -- =================================================================================================================
    -- UART TIMINGS VERIFICATION
    -- =================================================================================================================

    p_check_uart_timings : process is

        variable v_start_time     : time;
        variable v_start_bit_time : time;

    begin

        wait until rising_edge(tb_check_uart_timings);

        info("Checking UART timings on TX with value 0x5555_5555");

        -- For each byte
        for byte in 1 to 8 loop

            -- Wait for the start bit
            wait until falling_edge(tb_pad_o_uart_tx);
            v_start_bit_time := now;
            v_start_time     := now;

            wait until rising_edge(tb_pad_o_uart_tx);
            proc_check_time_in_range(now - v_start_bit_time, C_UART_BIT_TIME, C_UART_BIT_TIME_ACCURACY);
            v_start_bit_time := now;

            wait until falling_edge(tb_pad_o_uart_tx);
            proc_check_time_in_range(now - v_start_bit_time, C_UART_BIT_TIME, C_UART_BIT_TIME_ACCURACY);
            v_start_bit_time := now;

            wait until rising_edge(tb_pad_o_uart_tx);
            proc_check_time_in_range(now - v_start_bit_time, C_UART_BIT_TIME, C_UART_BIT_TIME_ACCURACY);
            v_start_bit_time := now;

            wait until falling_edge(tb_pad_o_uart_tx);
            proc_check_time_in_range(now - v_start_bit_time, C_UART_BIT_TIME, C_UART_BIT_TIME_ACCURACY);
            v_start_bit_time := now;

            wait until rising_edge(tb_pad_o_uart_tx);
            proc_check_time_in_range(now - v_start_bit_time, C_UART_BIT_TIME, C_UART_BIT_TIME_ACCURACY);
            v_start_bit_time := now;

            wait until falling_edge(tb_pad_o_uart_tx);
            proc_check_time_in_range(now - v_start_bit_time, 2.0 * C_UART_BIT_TIME, 2.0 * C_UART_BIT_TIME_ACCURACY);
            v_start_bit_time := now;

            wait until rising_edge(tb_pad_o_uart_tx);
            proc_check_time_in_range(now - v_start_bit_time, 2.0 * C_UART_BIT_TIME, 2.0 * C_UART_BIT_TIME_ACCURACY);
            v_start_bit_time := now;

            -- Check the total time for the byte transmission (start bit + 8 data bits + stop bit)
            proc_check_time_in_range(now - v_start_time, 9.0 * C_UART_BIT_TIME, 10.0 * C_UART_BIT_TIME_ACCURACY);

        end loop;

    end process p_check_uart_timings;

    -- =================================================================================================================
    -- SPI TIMINGS VERIFICATION
    -- =================================================================================================================

    p_check_spi_timings : process is

        variable v_start_time     : time;
        variable v_start_bit_time : time;

    begin
        wait until rising_edge(tb_check_spi_timings);

        info("");
        info("Checking SPI timings.");

        -- For each bit
        for bits in 1 to 8 loop

            -- CPHA = 0 and CPOL = 0
            wait until rising_edge(tb_pad_o_sclk);

            if (bits = 1) then
                v_start_time     := now;
                v_start_bit_time := now;
            else
                proc_check_time_in_range(now - v_start_bit_time, C_SPI_BIT_TIME, C_SPI_BIT_TIME_ACCURACY);
                v_start_bit_time := now;
            end if;

        end loop;

        -- We can only check 7 periods
        proc_check_time_in_range(now - v_start_time, 7 * C_SPI_BIT_TIME, 7 * C_SPI_BIT_TIME_ACCURACY);

    end process p_check_spi_timings;

    -- =================================================================================================================
    -- VGA TIMINGS VERIFICATION
    -- =================================================================================================================

    p_check_hsync_timings : process is

        variable v_start_time     : time;
        variable v_start_bit_time : time;

    begin
        wait until rising_edge(tb_check_hsync_timings);

        info("");
        info("Checking VGA horizontal synchronization timings.");

        wait until falling_edge(tb_pad_o_vga_hsync);
        v_start_time     := now;
        v_start_bit_time := now;

        wait until rising_edge(tb_pad_o_vga_hsync);
        proc_check_time_in_range(now - v_start_bit_time, C_H_SYNC_PULSE_TIME, C_H_SYNC_PULSE_TIME_ACCURACY);
        v_start_bit_time := now;

        wait until falling_edge(tb_pad_o_vga_hsync);
        proc_check_time_in_range(now - v_start_bit_time, C_H_HSYNC_HIGH_TIME, C_H_HSYNC_HIGH_TIME_ACCURACY);
        proc_check_time_in_range(now - v_start_time, C_H_WHOLE_LINE_TIME, C_H_WHOLE_LINE_TIME_ACCURACY);

    end process p_check_hsync_timings;

    p_check_vsync_timings : process is

        variable v_start_time     : time;
        variable v_start_bit_time : time;

    begin
        wait until rising_edge(tb_check_vsync_timings);

        info("");
        info("Checking VGA vertical synchronization timings.");

        wait until falling_edge(tb_pad_o_vga_vsync);
        v_start_time     := now;
        v_start_bit_time := now;

        wait until rising_edge(tb_pad_o_vga_vsync);
        proc_check_time_in_range(now - v_start_bit_time, C_V_SYNC_PULSE_TIME, C_V_SYNC_PULSE_TIME_ACCURACY);
        v_start_bit_time := now;

        wait until falling_edge(tb_pad_o_vga_vsync);
        proc_check_time_in_range(now - v_start_bit_time, C_V_HSYNC_HIGH_TIME, C_V_HSYNC_HIGH_TIME_ACCURACY);
        proc_check_time_in_range(now - v_start_time, C_V_WHOLE_LINE_TIME, C_V_WHOLE_LINE_TIME_ACCURACY);

    end process p_check_vsync_timings;

    -- =================================================================================================================
    -- TESTBENCH PROCESS
    -- =================================================================================================================

    p_test_runner : process is

        variable v_spi_slave_data : std_logic_vector(8 - 1 downto 0);
        variable v_switch_pattern : std_logic_vector(8 - 1 downto 0);

        -- =============================================================================================================
        -- proc_reset_dut
        -- Description: This procedure resets the DUT to a known state.
        --
        -- Parameters:
        --   None
        --
        -- Example:
        --   proc_reset_dut;
        --
        -- Notes:
        --  - This procedure is called at the beginning of each test to ensure the DUT starts from a known state.
        -- =============================================================================================================

        procedure proc_reset_dut (
            constant c_clock_cycles : positive := 50
        ) is
        begin

            -- Reset the DUT by setting the input state to all zeros
            tb_pad_i_arst_p        <= '1';

            tb_i_uart_select       <= '0';
            tb_i_uart_rx_manual    <= '1';
            tb_pad_i_switch        <= (others => '0');

            tb_i_read_addr         <= (others => '0');
            tb_i_read_addr_valid   <= '0';
            tb_i_write_address     <= (others => '0');
            tb_i_write_data        <= (others => '0');
            tb_i_write_valid       <= '0';

            tb_check_uart_timings  <= '0';

            tb_check_spi_timings   <= '0';

            tb_check_hsync_timings <= '0';
            tb_check_vsync_timings <= '0';

            wait for c_clock_cycles * C_CLK_PERIOD;

            -- De-assert reset
            tb_pad_i_arst_p        <= '0';

            -- Wait for the DUT to step over
            wait for 5 ns;

            -- Log the reset action
            info("");
            info("DUT has been reset.");

        end procedure proc_reset_dut;

        -- =============================================================================================================
        -- proc_uart_send_byte
        --
        -- Description: This procedure sends a byte ("manually") via the UART.
        --
        -- Parameters:
        --   byte : std_logic_vector - The byte to send.
        --
        -- Example:
        --   proc_uart_send_byte(uart_rx, x"30");
        -- =============================================================================================================

        procedure proc_uart_send_byte (
            signal   uart_rx      : out std_logic;
            constant byte_to_send : std_logic_vector(8 - 1 downto 0)
        ) is
        begin

            -- Select the manual UART
            if (tb_i_uart_select = '0') then
                tb_i_uart_select <= '1';
                wait for 200 ns;
            end if;

            -- Start bit
            uart_rx <= '0';
            wait for C_UART_BIT_TIME;

            -- Data bits (LSB to MSB)
            for bit_idx in byte_to_send'low to byte_to_send'high loop
                uart_rx <= byte_to_send(bit_idx);
                wait for C_UART_BIT_TIME;
            end loop;

            -- Stop bit
            uart_rx <= '1';
            wait for 1.1 * C_UART_BIT_TIME;

        end procedure proc_uart_send_byte;

        -- =============================================================================================================
        -- proc_uart_write
        --
        -- Description: This procedure writes a value to a specified UART register.
        --
        -- Parameters:
        --   reg   : t_reg            - The register to write to.
        --   value : std_logic_vector - The value to write to the register.
        --
        -- Example:
        --   proc_uart_write(C_REG_16_BITS, x"ABCD");
        -- =============================================================================================================

        procedure proc_uart_write (
            constant reg   : t_reg;
            constant value : std_logic_vector(32 - 1 downto 0)
        ) is
        begin

            info(
                "Writing value 0x" & to_hstring(value) & " to register " & reg.name &
                " at address 0x"   & to_hstring(reg.addr));

            -- Select the model UART
            if (tb_i_uart_select = '1') then
                tb_i_uart_select <= '0';
                wait for 200 ns;
            end if;

            -- Set up the write operation
            tb_i_write_address <= reg.addr;
            tb_i_write_data    <= value;
            tb_i_write_valid   <= '1';

            -- Wait for a short duration
            wait for 200 ns;

            -- De-assert the write valid signal
            tb_i_write_valid   <= '0';

            -- Wait for the write operation to complete
            wait for 1.1 * C_UART_WRITE_CMD_TIME;

        end procedure proc_uart_write;

        -- =============================================================================================================
        -- proc_uart_read
        --
        -- Description: This procedure reads a value from a specified UART register.
        --
        -- Parameters:
        --   reg : t_reg - The register to read from.
        --
        -- Example:
        --   proc_uart_read(C_REG_16_BITS);
        -- =============================================================================================================

        procedure proc_uart_read (
            constant reg : t_reg
        ) is
        begin

            info("Reading value from register " & reg.name & " at address 0x" & to_hstring(reg.addr));

            -- Select the model UART
            if (tb_i_uart_select = '1') then
                tb_i_uart_select <= '0';
                wait for 200 ns;
            end if;

            -- Wait some time before starting the read to avoid simulation stuck
            wait for 500 ns;

            -- Set up the read operation
            tb_i_read_addr       <= reg.addr;
            tb_i_read_addr_valid <= '1';

            -- Wait for the read operation to complete
            wait until rising_edge(tb_o_read_data_valid);

            -- De-assert the read valid signal after completion
            tb_i_read_addr_valid <= '0';

        end procedure proc_uart_read;

        -- =============================================================================================================
        -- proc_uart_check
        --
        -- Description: This procedure checks if the read value from a specified UART register matches the expected
        --              value.
        --
        -- Parameters:
        --   reg            : t_reg            - The register to check.
        --   expected_value : std_logic_vector - The expected value to compare against.
        --
        -- Example:
        --   proc_uart_check(C_REG_16_BITS, x"ABCD");
        -- =============================================================================================================

        procedure proc_uart_check (
            constant reg            : t_reg;
            constant expected_value : std_logic_vector(32 - 1 downto 0)
        ) is
        begin

            -- Read the register value
            proc_uart_read(reg);

            -- Check if the read value matches the expected value
            check_equal(
                tb_o_read_data,
                expected_value,
                "Check register " & reg.name & ": expected 0x" & to_hstring(expected_value) &
                ", got 0x"        & to_hstring(tb_o_read_data));

        end procedure proc_uart_check;

        -- =============================================================================================================
        -- proc_uart_check_default_value
        --
        -- Description: This procedure checks if the default value of a specified UART register matches the expected
        --              reset value.
        --
        -- Parameters:
        --   reg : t_reg - The register to check.
        --
        -- Example:
        --   proc_uart_check_default_value(C_REG_16_BITS);
        -- =============================================================================================================

        procedure proc_uart_check_default_value (
            constant reg : t_reg
        ) is
        begin

            info("");
            info("Checking register " & reg.name & " value after reset");

            -- Check the default value
            proc_uart_check(reg, reg.data);

        end procedure proc_uart_check_default_value;

        -- =============================================================================================================
        -- proc_uart_check_read_only
        --
        -- Description: This procedure checks if a specified UART register is read-only by attempting to write to it
        --              and verifying that the value remains unchanged.
        --
        -- Parameters:
        --   reg : t_reg - The register to check.
        --
        -- Example:
        --   proc_uart_check_read_only(C_REG_16_BITS);
        -- =============================================================================================================

        procedure proc_uart_check_read_only (
            constant reg : t_reg
        ) is
        begin

            info("");
            info("Checking register " & reg.name & " is in read-only");

            -- Attempt to write an incorrect value to the register
            proc_uart_write(reg, not reg.data);

            -- Check if the register value remains unchanged
            proc_uart_check(reg, reg.data);

        end procedure proc_uart_check_read_only;

        -- =============================================================================================================
        -- proc_uart_check_read_write
        --
        -- Description: This procedure checks if a specified UART register is read-write by writing a value to it and
        --              verifying that the value is correctly updated.
        --
        -- Parameters:
        --   reg : t_reg - The register to check.
        --
        -- Example:
        --   proc_uart_check_read_write(C_REG_16_BITS);
        -- =============================================================================================================

        procedure proc_uart_check_read_write (
            constant reg : t_reg
        ) is
            variable v_write_value    : std_logic_vector(32 - 1 downto 0);
            variable v_expected_value : std_logic_vector(32 - 1 downto 0);
        begin

            info("");
            info("Checking register " & reg.name & " is in read-write");

            -- Toggle all bits then derive the expected value from stable register bits
            v_write_value    := not reg.data;
            v_expected_value := (reg.data and not reg.writable_bits_mask) or (v_write_value and reg.writable_bits_mask);

            -- Write the toggled value to the register
            proc_uart_write(reg, v_write_value);

            -- Check if the register value is updated correctly
            proc_uart_check(reg, v_expected_value);

        end procedure proc_uart_check_read_write;

        -- =============================================================================================================
        -- proc_spi_write
        -- Description: Writes a byte value to the SPI master module.
        --
        -- Parameters:
        --   value - 8-bit data to transmit via SPI
        --
        -- Example:
        --   proc_spi_write(x"AB");
        --
        -- Notes:
        --  - This procedure applies the data on I_TX_BYTE and pulses I_TX_BYTE_VALID.
        --  - Appropriate setup and hold times are observed.
        -- =============================================================================================================

        procedure proc_spi_write (
            constant value : std_logic_vector(8 - 1 downto 0)
        ) is
        begin

            info("Sending value 0x" & to_hstring(value) & " to SPI master");

            -- Write the data
            proc_uart_write(C_REG_SPI_TX_CONTROL, x"0000_01" & value);

        end procedure proc_spi_write;

        -- =============================================================================================================
        -- proc_spi_check
        -- Description: Writes a value to SPI master and verifies correct transmission and reception.
        --
        -- Parameters:
        --   value - 8-bit data to transmit and verify
        --
        -- Example:
        --   proc_spi_check(x"CD");
        --
        -- Notes:
        --  - This procedure verifies both MOSI (master output) and MISO (master input) paths.
        --  - Uses VUnit stream verification for MOSI path.
        --  - Directly checks O_RX_BYTE for MISO path.
        -- =============================================================================================================

        procedure proc_spi_check (
            constant value : std_logic_vector(8 - 1 downto 0)
        ) is
        begin

            info("");
            info("Checking SPI transaction is correct.");

            proc_spi_write(value);

            -- Retrieve data from SPI slave stream (MOSI path verification)
            pop_stream(net, C_SLAVE_STREAM, v_spi_slave_data);

            -- Verify MOSI path
            check_equal(v_spi_slave_data, value,
                "MOSI Verification: Slave received correct data from Master");

            -- Read MISO register data
            proc_uart_check(C_REG_SPI_RX_DATA, x"0000_00" & value);

        end procedure proc_spi_check;

        -- =============================================================================================================
        -- proc_vga_check_outputs
        -- Description: Checks the VGA output signals for a given expected color value.
        --
        -- Parameters:
        --   value - 12-bit data to transmit and verify (4 bits per color channel)
        --
        -- Example:
        --   proc_vga_check_outputs(x"ABC");
        --
        -- =============================================================================================================

        procedure proc_vga_check_outputs (
            constant value : std_logic_vector(12 - 1 downto 0)
        ) is
        begin

            info("");
            info("Writing VGA output signals into register " & C_REG_VGA_COLOR_CONTROL.name &
                " with value 0x" & to_hstring(value));

            proc_uart_write(C_REG_VGA_COLOR_CONTROL, x"0000_0" & value);

            --
            -- Wait for the VGA output to be active
            --

            -- Wait for start of active frame (after VSYNC pulse + back porch)
            wait until rising_edge(tb_pad_o_vga_vsync);
            wait for C_V_BACK_PORCH * C_H_WHOLE_LINE_TIME;

            -- Wait for start of active line (after HSYNC pulse + back porch)
            wait until rising_edge(tb_pad_o_vga_hsync);
            wait for C_H_BACK_PORCH * C_H_VGA_PIXEL_BIT_TIME;
            -- Sample after the pixel edge to avoid reading the previous blanking value
            wait for C_H_VGA_PIXEL_BIT_TIME / 2;

            -- Check the VGA output signals match the expected value
            check_equal(tb_pad_o_vga_red,   value(11 downto 8), "Checking VGA red output");
            check_equal(tb_pad_o_vga_green, value( 7 downto 4), "Checking VGA green output");
            check_equal(tb_pad_o_vga_blue,  value( 3 downto 0), "Checking VGA blue output");

        end procedure proc_vga_check_outputs;

    begin

        -- Set up the test runner
        test_runner_setup(runner, RUNNER_CFG);

        -- Show PASS log messages for checks
        show(get_logger(default_checker), display_handler, pass);

        -- Set time unit for display handler
        set_format(display_handler, log_time_unit => ms);

        -- Disable stop on errors from my_logger and its children
        disable_stop(get_logger(default_checker), error);

        while test_suite loop

            if run("test_top_fpga_registers") then

                -- Reset values
                proc_reset_dut;
                wait for 100 us;

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking default register values");
                info("-----------------------------------------------------------------------------");

                proc_uart_check_default_value(C_REG_GIT_HASH);
                proc_uart_check_default_value(C_REG_GIT_STATUS);
                proc_uart_check_default_value(C_REG_FPGA_ID);
                proc_uart_check_default_value(C_REG_START_BIT_ERROR_COUNTER);
                proc_uart_check_default_value(C_REG_STOP_BIT_ERROR_COUNTER);
                proc_uart_check_default_value(C_REG_TEST_REGISTER_1);
                proc_uart_check_default_value(C_REG_TEST_REGISTER_2);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking read-only registers");
                info("-----------------------------------------------------------------------------");

                proc_uart_check_read_only(C_REG_GIT_HASH);
                proc_uart_check_read_only(C_REG_GIT_STATUS);
                proc_uart_check_read_only(C_REG_FPGA_ID);
                proc_uart_check_read_only(C_REG_START_BIT_ERROR_COUNTER);
                proc_uart_check_read_only(C_REG_STOP_BIT_ERROR_COUNTER);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking read-write registers");
                info("-----------------------------------------------------------------------------");

                proc_uart_check_read_write(C_REG_TEST_REGISTER_1);
                proc_uart_check_read_write(C_REG_TEST_REGISTER_2);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Writing some values to read-write registers");
                info("-----------------------------------------------------------------------------");

                proc_uart_write(C_REG_TEST_REGISTER_1, x"1234_ABCD");
                proc_uart_check(C_REG_TEST_REGISTER_1, x"1234_ABCD");

                proc_uart_write(C_REG_TEST_REGISTER_2, x"6789_EF01");
                proc_uart_check(C_REG_TEST_REGISTER_2, x"6789_EF01");

            elsif (run("test_uart_robustness")) then

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Sending read command with invalid start bit in char 'R'");
                info("-----------------------------------------------------------------------------");

                -- Select the manual UART
                tb_i_uart_select <= '1';

                info("Sending command R00\n -> Invalid start bit in 'R'");

                -- Send a byte (0x52) with invalid start bit
                tb_i_uart_rx_manual <= '0';
                wait for 0.25 * C_UART_BIT_TIME; -- Invalid start bit (too short)
                tb_i_uart_rx_manual <= '1';      -- Sudden change to high
                wait for 0.75 * C_UART_BIT_TIME; -- Complete the rest of the start bit duration
                tb_i_uart_rx_manual <= '0';      -- Bit 0
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '1';      -- Bit 1
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0';      -- Bit 2
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0';      -- Bit 3
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '1';      -- Bit 4
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0';      -- Bit 5
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '1';      -- Bit 6
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0';      -- Bit 7
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '1';      -- Stop bit
                wait for 1.1 * C_UART_BIT_TIME;

                -- Send valid 2 bytes 0x30
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"30");
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"30");

                -- Send valid byte 0x0D
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"0D");

                -- Wait some time longer than the response
                wait for 1.1 * C_UART_READ_CMD_TIME;

                -- Ensure UART TX remains stable high and send no data to this invalid read command
                check_equal(
                    tb_pad_o_uart_tx = '1' and tb_pad_o_uart_tx'stable(C_UART_READ_CMD_TIME),
                    True,
                    "Ensuring UART not responding when sending read command with invalid start bit in char 'R'");

                -- Check that the start bit error counter has incremented
                proc_uart_check(C_REG_START_BIT_ERROR_COUNTER, x"0000_0001");

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Sending read command with invalid stop bit in char 'R'");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                info("Sending command R00\n -> Invalid stop bit in 'R'");

                -- Select the manual UART
                tb_i_uart_select <= '1';

                -- Send a byte (0x52) with invalid stop bit
                tb_i_uart_rx_manual <= '0';
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0'; -- Bit 0
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '1'; -- Bit 1
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0'; -- Bit 2
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0'; -- Bit 3
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '1'; -- Bit 4
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0'; -- Bit 5
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '1'; -- Bit 6
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0'; -- Bit 7
                wait for C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '0'; -- Stop bit too long
                wait for 2 * C_UART_BIT_TIME;
                tb_i_uart_rx_manual <= '1'; -- End of stop bit
                wait for 1.1 * C_UART_BIT_TIME;

                -- Send valid 2 bytes 0x30
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"30");
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"30");

                -- Send valid byte 0x0D
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"0D");

                -- Wait some time longer than the response
                wait for 1.1 * C_UART_READ_CMD_TIME;

                -- Ensure UART TX remains stable high and send no data to this invalid read command
                check_equal(
                    tb_pad_o_uart_tx = '1' and tb_pad_o_uart_tx'stable(C_UART_READ_CMD_TIME),
                    True,
                    "Ensuring UART not responding when sending read command with invalid stop bit in char 'R'");

                proc_uart_check(C_REG_STOP_BIT_ERROR_COUNTER, x"0000_0001");

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking UART timings with value 0x5555_5555");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Enable the timings check
                tb_check_uart_timings <= '1';

                proc_uart_write(C_REG_TEST_REGISTER_1, x"5555_5555");
                proc_uart_read (C_REG_TEST_REGISTER_1);

                wait for C_UART_READ_CMD_TIME;

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Sending read commands with invalid CR");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                info("");
                info("Sending read command R01\n -> Missing \r");

                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"52");
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"30");
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"31");
                proc_uart_send_byte(tb_i_uart_rx_manual, 8x"0A"); -- Missing CR

                wait for C_UART_READ_CMD_TIME;

                -- Ensure UART TX remains stable high and send no data to this invalid read command
                check_equal(
                    tb_pad_o_uart_tx = '1' and tb_pad_o_uart_tx'stable(C_UART_READ_CMD_TIME),
                    True,
                    "Ensuring UART not responding when sending read command with invalid \r");

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Sending write commands with invalid CR");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Read default value before write attempt
                proc_uart_check(C_REG_TEST_REGISTER_1, C_REG_TEST_REGISTER_1.data);

                info("");
                info("Sending write command WFF1234ABCD\n -> Missing \r");

                proc_uart_send_byte(tb_i_uart_rx_manual, x"57");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"46");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"46");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"31");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"32");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"33");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"34");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"39");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"40");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"41");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"42");
                proc_uart_send_byte(tb_i_uart_rx_manual, x"0A"); -- Missing CR

                -- Read back the register to ensure the data was not written
                proc_uart_check(C_REG_TEST_REGISTER_1, C_REG_TEST_REGISTER_1.data);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Sending 8 bytes with invalid start bits in a row");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Check value is 0 before sending invalid start bits
                proc_uart_check(C_REG_START_BIT_ERROR_COUNTER, x"0000_0000");

                -- Select the manual UART
                tb_i_uart_select <= '1';

                for idx in 1 to 8 loop
                    tb_i_uart_rx_manual <= '0';
                    wait for 0.25 * C_UART_BIT_TIME; -- Invalid start bit (too short)
                    tb_i_uart_rx_manual <= '1';      -- Sudden change to high
                    wait for 0.75 * C_UART_BIT_TIME; -- Complete the rest of the start bit duration
                    tb_i_uart_rx_manual <= '0';      -- Bit 0
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '1';      -- Skipping the rest of the bits for brevity
                    wait for C_UART_WRITE_CMD_TIME;  -- Wait > time than entire command to not catch invalid stop bits
                end loop;

                -- Check that the start bit error counter has incremented by 8
                proc_uart_check(C_REG_START_BIT_ERROR_COUNTER, x"0000_0008");

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Sending 3 bytes with invalid stop bits in a row");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Check value is 0 before sending invalid stop bits
                proc_uart_check(C_REG_STOP_BIT_ERROR_COUNTER, x"0000_0000");

                -- Select the manual UART
                tb_i_uart_select <= '1';

                for idx in 1 to 3 loop
                    tb_i_uart_rx_manual <= '0';
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '1'; -- Bit 0
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '1'; -- Bit 1
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '1'; -- Bit 2
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '0'; -- Bit 3
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '0'; -- Bit 4
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '0'; -- Bit 5
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '1'; -- Bit 6
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '0'; -- Bit 7
                    wait for C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '0'; -- Stop bit too long
                    wait for 2 * C_UART_BIT_TIME;
                    tb_i_uart_rx_manual <= '1'; -- End of stop bit
                    wait for 1.1 * C_UART_BIT_TIME;
                end loop;

                -- Check that the stop bit error counter has incremented by 3
                proc_uart_check(C_REG_STOP_BIT_ERROR_COUNTER, x"0000_0003");

            elsif (run("test_switches_toggling_and_led")) then

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking register " & C_REG_IOS_STATUS.name & " characteristics (read-only)");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Check default value
                proc_uart_check_default_value(C_REG_IOS_STATUS);

                -- Check register is in read-only
                proc_uart_check_read_only(C_REG_IOS_STATUS);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking LED is on after reset");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Check that the LED is on after reset
                proc_uart_check(C_REG_IOS_STATUS, x"0000_0100");
                check_equal(tb_pad_o_led_0, '1', "Checking LED is on after reset");
                check_equal(tb_pad_o_led_0'stable(100 us), True, "Checking LED remains on after reset");

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Toggling input switches - Testing zero and one-hot patterns");
                info("-----------------------------------------------------------------------------");

                for idx in 0 to 8 loop

                    v_switch_pattern := (others => '0');

                    if (idx > 0) then
                        v_switch_pattern(idx - 1) := '1';
                    end if;

                    -- Set switches according to bit pattern
                    tb_pad_i_switch <= v_switch_pattern;
                    wait for 1 ns; -- Signal propagation

                    info("");
                    info("Testing combination:"                      &
                        " SW7=" & std_logic'image(tb_pad_i_switch(7)) &
                        " SW6=" & std_logic'image(tb_pad_i_switch(6)) &
                        " SW5=" & std_logic'image(tb_pad_i_switch(5)) &
                        " SW4=" & std_logic'image(tb_pad_i_switch(4)) &
                        " SW3=" & std_logic'image(tb_pad_i_switch(3)) &
                        " SW2=" & std_logic'image(tb_pad_i_switch(2)) &
                        " SW1=" & std_logic'image(tb_pad_i_switch(1)) &
                        " SW0=" & std_logic'image(tb_pad_i_switch(0)));

                    proc_uart_check(C_REG_IOS_STATUS, x"0000_01" & v_switch_pattern);
                end loop;

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Testing some arbitrary patterns on input switches");
                info("-----------------------------------------------------------------------------");

                info("");
                info("Testing combination: SW7='1' SW6='0' SW5='1' SW4='0' SW3='1' SW2='0' SW1='1' SW0='0'");
                tb_pad_i_switch <= "10101010"; -- 0xAA
                wait for 1 ns;                 -- Signal propagation
                proc_uart_check(C_REG_IOS_STATUS, x"0000_01AA");

                info("");
                info("Testing combination: SW7='0' SW6='1' SW5='0' SW4='1' SW3='0' SW2='1' SW1='0' SW0='1'");
                tb_pad_i_switch <= "01010101"; -- 0x55
                wait for 1 ns;                 -- Signal propagation
                proc_uart_check(C_REG_IOS_STATUS, x"0000_0155");

                info("");
                info("Testing combination: SW7='1' SW6='1' SW5='1' SW4='1' SW3='1' SW2='1' SW1='1' SW0='1'");
                tb_pad_i_switch <= "11111111"; -- 0xFF
                wait for 1 ns;                 -- Signal propagation
                proc_uart_check(C_REG_IOS_STATUS, x"0000_01FF");

                info("");
                info("Testing combination: SW7='0' SW6='0' SW5='1' SW4='0' SW3='0' SW2='0' SW1='1' SW0='0'");
                tb_pad_i_switch <= "00101000"; -- 0x28
                wait for 1 ns;                 -- Signal propagation
                proc_uart_check(C_REG_IOS_STATUS, x"0000_0128");

            elsif (run("test_spi")) then

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Testing SPI TX and RX registers");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Check default value
                proc_uart_check_default_value(C_REG_SPI_TX_CONTROL);
                proc_uart_check_default_value(C_REG_SPI_RX_DATA);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking SPI RX register is in read-only");
                info("-----------------------------------------------------------------------------");

                -- Check RX register is in read-only. Start with reading, else the write will
                -- change the value and make the read-only check invalid
                proc_uart_check_read_only(C_REG_SPI_RX_DATA);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking SPI TX register is in read-write");
                info("-----------------------------------------------------------------------------");

                -- Check TX register is in read-write and check data is matching
                -- Bit 8 is a singlepulse bit which will be cleared by hardware after write
                -- so only check the lower 8 bits are correctly written and read back
                proc_uart_check_read_write(C_REG_SPI_TX_CONTROL);

                pop_stream(net, C_SLAVE_STREAM, v_spi_slave_data);
                check_equal(v_spi_slave_data, not(C_REG_SPI_TX_CONTROL.data(8 - 1 downto 0)),
                    "MOSI Verification: Slave received correct data from Master");

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Testing SPI output");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                proc_spi_check(x"55");
                proc_spi_check(x"AB");
                proc_spi_check(x"1E");

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Testing SPI timings");
                info("-----------------------------------------------------------------------------");

                tb_check_spi_timings <= '1';
                wait for 2 * C_CLK_PERIOD;
                tb_check_spi_timings <= '0';
                proc_spi_write(x"55");

                wait for 2 * C_SPI_TRANSACTION_TIME;

                tb_check_spi_timings <= '1';
                wait for 2 * C_CLK_PERIOD;
                tb_check_spi_timings <= '0';
                proc_spi_write(x"AB");

                wait for 2 * C_SPI_TRANSACTION_TIME;

            elsif (run("test_vga")) then

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Testing VGA register");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                proc_uart_check_default_value(C_REG_VGA_COLOR_CONTROL);
                proc_uart_check_read_write(C_REG_VGA_COLOR_CONTROL);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Write some datas to the VGA register");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                proc_uart_write(C_REG_VGA_COLOR_CONTROL, x"0000_0ABC");
                wait for 10 us;
                proc_uart_check(C_REG_VGA_COLOR_CONTROL, x"0000_0ABC");

                proc_uart_write(C_REG_VGA_COLOR_CONTROL, x"0000_0F00");
                wait for 10 us;
                proc_uart_check(C_REG_VGA_COLOR_CONTROL, x"0000_0F00");

                proc_uart_write(C_REG_VGA_COLOR_CONTROL, x"0000_00F0");
                wait for 10 us;
                proc_uart_check(C_REG_VGA_COLOR_CONTROL, x"0000_00F0");

                proc_uart_write(C_REG_VGA_COLOR_CONTROL, x"0000_0F0F");
                wait for 10 us;
                proc_uart_check(C_REG_VGA_COLOR_CONTROL, x"0000_0F0F");

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking VGA RGB outputs are matching configuration");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                proc_vga_check_outputs(C_VGA_VECTOR_TEST_1);
                proc_vga_check_outputs(C_VGA_VECTOR_TEST_2);
                proc_vga_check_outputs(C_VGA_VECTOR_TEST_3);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking VGA horizontal synchronization timings");
                info("-----------------------------------------------------------------------------");

                tb_check_hsync_timings <= '1';
                wait for 2.1 * C_H_WHOLE_LINE_TIME;

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking VGA vertical synchronization timings");
                info("-----------------------------------------------------------------------------");

                tb_check_vsync_timings <= '1';
                wait for 2.1 * C_V_WHOLE_LINE_TIME;

            elsif (run("test_bad_addr_alarm")) then

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking bad address registers default value");
                info("-----------------------------------------------------------------------------");

                proc_uart_check_default_value(C_REG_BAD_ADDRESS_COUNTER);
                proc_uart_check_default_value(C_REG_BAD_ADDRESS_RESET_CONFIG);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking " & C_REG_BAD_ADDRESS_COUNTER.name & " is in read-only mode");
                info("-----------------------------------------------------------------------------");

                proc_uart_check_read_only(C_REG_BAD_ADDRESS_COUNTER);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Checking " & C_REG_BAD_ADDRESS_RESET_CONFIG.name & " is in read-write mode");
                info("-----------------------------------------------------------------------------");

                proc_uart_check_read_write(C_REG_BAD_ADDRESS_RESET_CONFIG);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Testing that no reset is performed when the enable bit is not set in " &
                    C_REG_BAD_ADDRESS_RESET_CONFIG.name);
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Write to a test register to ensure it is not reset by the bad address alarm
                proc_uart_write(C_REG_TEST_REGISTER_1, x"1234_ABCD");
                proc_uart_check(C_REG_TEST_REGISTER_1, x"1234_ABCD");

                for idx in 1 to C_MAX_BAD_ADDRESS_COUNT + 5 loop
                    proc_uart_read(C_INVALID_REG);
                end loop;

                -- Check that the bad address counter is >= C_MAX_BAD_ADDRESS_COUNT
                proc_uart_check(
                    C_REG_BAD_ADDRESS_COUNTER,
                    std_logic_vector(to_unsigned(C_MAX_BAD_ADDRESS_COUNT + 5, 32)));

                -- Check that the test register was not reset
                proc_uart_check(C_REG_TEST_REGISTER_1, x"1234_ABCD");

                info("");
                info("Enabling it should reset the device instantly");

                proc_uart_write(C_REG_BAD_ADDRESS_RESET_CONFIG,
                    x"0000_01" & C_REG_BAD_ADDRESS_RESET_CONFIG.data(7 downto 0));
                proc_uart_check(C_REG_TEST_REGISTER_1, C_REG_TEST_REGISTER_1.data);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Testing that a reset is performed when the enable bit is set in " &
                    C_REG_BAD_ADDRESS_RESET_CONFIG.name);
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Enable the reset on bad address alarm
                proc_uart_write(C_REG_BAD_ADDRESS_RESET_CONFIG,
                    x"0000_01" & C_REG_BAD_ADDRESS_RESET_CONFIG.data(7 downto 0));

                -- Write to a test register to ensure it is not reset by the bad address alarm
                proc_uart_write(C_REG_TEST_REGISTER_1, x"1234_ABCD");
                proc_uart_check(C_REG_TEST_REGISTER_1, x"1234_ABCD");

                for idx in 1 to C_MAX_BAD_ADDRESS_COUNT loop
                    if (idx <= C_MAX_BAD_ADDRESS_COUNT - 1) then
                        proc_uart_read(C_INVALID_REG);
                    else
                        -- Workaround to avoid assertion failure in uart_slave after the reset
                        proc_uart_write(C_INVALID_REG, x"0000_0000");
                    end if;
                end loop;

                -- The register must contain its reset value.
                proc_uart_check(C_REG_TEST_REGISTER_1, C_REG_TEST_REGISTER_1.data);

                info("");
                info("-----------------------------------------------------------------------------");
                info(" Testing that a reset is performed when the enable bit is set in " &
                    C_REG_BAD_ADDRESS_RESET_CONFIG.name & " and different max count value");
                info("-----------------------------------------------------------------------------");

                -- Reset DUT
                proc_reset_dut;
                wait for 100 us;

                -- Enable the reset on bad address alarm and set the max count to 4
                proc_uart_write(C_REG_BAD_ADDRESS_RESET_CONFIG, x"0000_0104");

                -- Write to a test register to ensure it is not reset by the bad address alarm
                proc_uart_write(C_REG_TEST_REGISTER_1, x"1234_ABCD");
                proc_uart_check(C_REG_TEST_REGISTER_1, x"1234_ABCD");

                for idx in 1 to 4 loop
                    if (idx <= 4 - 1) then
                        proc_uart_read(C_INVALID_REG);
                    else
                        -- Workaround to avoid assertion failure in uart_slave after the reset
                        proc_uart_write(C_INVALID_REG, x"0000_0000");
                    end if;
                end loop;

                -- The register must contain its reset value.
                proc_uart_check(C_REG_TEST_REGISTER_1, C_REG_TEST_REGISTER_1.data);

            end if;

        end loop;

        -- End simulation
        test_runner_cleanup(runner);

    end process p_test_runner;

end architecture TB_TOP_FPGA_ARCH;
