# UART

The UART IP contains the receiver, transmitter, and AXI-Lite bridge used by the FPGA design.

* RTL: `rtl/`
* VUnit tests: `dv/tb/`, run with `uv run hw/ip/uart/dv/run.py`
* Coverage selection: `dv/coverage.spec`
* User documentation: [`UART documentation`](doc/uart_axi_lite_bridge.md)
