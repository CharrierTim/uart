# Modules

The following modules are included in the FPGA:

| Module                                                                  | Purpose                                                                 |
| ----------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| [Top FPGA](../top_fpga/doc/top_fpga.md)                                 | Top-level integration module.                                           |
| [Clock and Reset Manager](../ip/clk_rst_manager/doc/clk_rst_manager.md) | Generates the clocks and resets for the FPGA.                           |
| [Internal Registers](../ip/regblock/doc/regblock.md)                    | Defines the AXI4-Lite register map and hardware-facing register fields. |
| [UART AXI-Lite Bridge](../ip/uart/doc/uart_axi_lite_bridge.md)          | Converts ASCII UART commands into AXI4-Lite register transactions.      |
| [UART RX](../ip/uart/doc/uart_rx.md)                                    | Synchronizes, filters, samples, and decodes incoming UART frames.       |
| [UART TX](../ip/uart/doc/uart_tx.md)                                    | Serializes bytes into UART frames.                                      |
| [SPI Master](../ip/spi/doc/spi_master.md)                               | Performs configurable full-duplex SPI transactions.                     |
| [VGA Controller](../ip/vga/doc/vga_controller.md)                       | Generates VGA timing and one color output (1024x768@60Hz).              |

See the [Top FPGA](../top_fpga/doc/top_fpga.md) module for a block diagram showing how these modules are connected.
