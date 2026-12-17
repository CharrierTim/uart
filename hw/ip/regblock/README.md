# Register Block

The AXI-Lite register block is generated from [`data/regblock.rdl`](data/regblock.rdl).
It provides the control/status registers used by the FPGA top level.

* Generated RTL: `rtl/`
* Documentation: [`doc/regblock.md`](doc/regblock.md)
* VUnit tests: `dv/tb/`, run with `uv run hw/ip/regblock/dv/run.py`
* Regenerate RTL: `uv run tools/peakrdl/script/generate_regblock.py`
