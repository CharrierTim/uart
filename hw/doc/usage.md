# Usage

## Prerequisites

* **Python**: Version 3.11 or higher
* At least one supported simulator: [**NVC**](https://github.com/nickg/nvc/releases),
    [**GHDL**](https://github.com/ghdl/ghdl/releases), [**JanusHDL**](https://que.no/janushdl/) or
    **QuestaSim/ModelSim**
* **Vivado**: Version 2025.2 (only required for synthesis and implementation)

Known-tested simulator versions:

* [**NVC**](https://github.com/nickg/nvc/releases):
  `r1.23.1`; also tested with `r1.18.2`, `r1.19.3`, `r1.20.1`, `r1.21.1`, `r1.22.0`, and `r1.23.0`
* [**GHDL**](https://github.com/ghdl/ghdl/releases/tag/v6.0.0-rc2): `6.0.0-rc2`
* [**JanusHDL**](https://que.no/janushdl/): `0.37.0` and `0.39.0`
* **QuestaSim**: `Questa Altera Starter FPGA Edition-64 vsim 2025.2 Simulator 2025.05 May 31 2025`

## Installation

### 1. Clone the Repository

Clone the repo and initialize the submodules:

``` bash
git clone --recursive https://github.com/CharrierTim/uart.git
cd uart
```

If you already cloned the repository without `--recursive`, initialize the submodules:

``` bash
git submodule update --init --recursive
```

### 2. Set Up Python Environment

!!! bug

    `uv` requires version >= 0.11.15

    Without a higher or equal version, you may encounter an error with `VUnit`.
    See [this issue](https://github.com/astral-sh/uv/issues/9822) for more details.

Create the project environment and install the dependencies. `uv sync` uses `uv.lock`;
`pip install .` resolves dependencies from the project metadata instead.

=== "Linux/macOS"

    === "`uv`"

        ``` bash
        uv sync
        ```

    === "`pip`"

        ``` bash
        python3 -m venv .venv
        source .venv/bin/activate
        pip install .
        ```

=== "Windows"

    === "`uv`"

        ``` bash
        uv sync
        ```

    === "`pip`"

        ``` bash
        python -m venv .venv
        .venv\Scripts\activate
        pip install .
        ```

## Running Tests

!!! note

    The top-level examples below use `--without_unisim` and the included behavioral PLL model, so
    they do not require Vivado's precompiled Unisim/Unifast libraries. To use the Xilinx PLL
    simulation netlist instead, omit `--without_unisim` and make Vivado's simulation libraries
    available. For example, use `nvc --install vivado` with NVC or
    `jhdl lib compile amd <path-to-Vivado-data>` with JanusHDL.

### Basic Test Execution

To run the top-level FPGA testbench:

=== "Linux/macOS"

    === "`uv`"

        ``` bash
        uv run hw/top_fpga/dv/run.py --without_unisim
        ```

    === "`pip`"

        ``` bash
        source .venv/bin/activate
        python3 hw/top_fpga/dv/run.py --without_unisim
        ```

=== "Windows"

    === "`uv`"

        ``` bash
        uv run hw/top_fpga/dv/run.py --without_unisim
        ```

    === "`pip`"

        ``` bash
        .venv\Scripts\activate
        python hw/top_fpga/dv/run.py --without_unisim
        ```

### Parallel Execution

Run testcases in parallel using multiple threads for faster execution:

=== "Linux/macOS"

    === "`uv`"

        ``` bash
        uv run hw/top_fpga/dv/run.py -p0 --without_unisim
        ```

    === "`pip`"

        ``` bash
        source .venv/bin/activate
        python3 hw/top_fpga/dv/run.py -p0 --without_unisim
        ```

=== "Windows"

    === "`uv`"

        ``` bash
        uv run hw/top_fpga/dv/run.py -p0 --without_unisim
        ```

    === "`pip`"

        ``` bash
        .venv\Scripts\activate
        python hw/top_fpga/dv/run.py -p0 --without_unisim
        ```

Where:

* `-p0`: Lets VUnit choose the number of parallel workers from the available CPU cores.
* `-p<N>`: Runs with N parallel threads (e.g., `-p4` for 4 threads)

### Coverage Analysis

Enable code coverage collection and generate an HTML coverage report:

=== "Linux/macOS"

    === "`uv`"

        ``` bash
        uv run hw/top_fpga/dv/run.py --coverage --without_unisim
        ```

    === "`pip`"

        ``` bash
        source .venv/bin/activate
        python3 hw/top_fpga/dv/run.py --coverage --without_unisim
        ```

=== "Windows"

    === "`uv`"

        ``` bash
        uv run hw/top_fpga/dv/run.py --coverage --without_unisim
        ```

    === "`pip`"

        ``` bash
        .venv\Scripts\activate
        python hw/top_fpga/dv/run.py --coverage --without_unisim
        ```

Reports are generated under `vunit_out/coverage_report_<testbench_names>_<simulator>/`
when using the default VUnit output directory. For example, the FPGA testbench with NVC
uses `vunit_out/coverage_report_tb_top_fpga_nvc/`.

## Generating the bitstream

Run the following command from the project root:

``` bash
vivado -mode batch -nojournal -source hw/syn/scripts/run_synthesis.tcl
```

## Additional Options

* `--vhdl-ls`: Generate a `vhdl_ls` configuration file for
    [vhdl_ls](https://github.com/VHDL-LS/rust_hdl_vscode) language server integration. The file will
    be generated in the project root as `vhdl_ls.toml`. This mode does not require a simulator, and
    simulator selection flags are accepted but ignored.

When Vivado Unisim sources are unavailable, both simulation and VHDL-LS generation require
`--without_unisim` explicitly to select the behavioral PLL model.

The script uses the simulator selected on the command line or via `VUNIT_SIMULATOR`.
Otherwise it tries NVC, GHDL, QuestaSim/ModelSim, then JanusHDL, in that order.

* `--nvc`: Use `nvc` as the simulator.
* `--ghdl`: Use `GHDL` as the simulator.
* `--questa` or `--modelsim`: Use `QuestaSim`/`ModelSim` as the simulator.
* `--janushdl` or `--jhdl`: Use JanusHDL (`jhdl` must be on `PATH`).
* `--without-unisim`: Use a custom behavioral PLL model (faster simulation without needing Vivado
    pre-compiled libraries)

Run the following command to get more help with `VUnit` options:

=== "Linux/macOS"

    === "`uv`"

        ``` bash
        uv run hw/top_fpga/dv/run.py --help
        ```

    === "`pip`"

        ``` bash
        python3 hw/top_fpga/dv/run.py --help
        ```

=== "Windows"

    === "`uv`"

        ``` bash
        uv run hw/top_fpga/dv/run.py --help
        ```

    === "`pip`"

        ``` bash
        .venv\Scripts\activate
        python hw/top_fpga/dv/run.py --help
        ```

## Control and Status Register (CSR) Automation

The project uses [SystemRDL](https://github.com/systemrdl) standard to generate the AXI-Lite
register block using [PeakRDL-regblock-vhdl](https://peakrdl-regblock-vhdl.readthedocs.io/) for VHDL
code generation.

The register description file is defined in `hw/ip/regblock/data/regblock.rdl`.

To generate the register block, run the following command in the `root` folder:

=== "Linux/macOS"

    === "`uv`"

        ``` bash
        uv run tools/peakrdl/script/generate_regblock.py
        ```

    === "`pip`"

        ``` bash
        source .venv/bin/activate
        python3 tools/peakrdl/script/generate_regblock.py
        ```

=== "Windows"

    === "`uv`"

        ``` bash
        uv run tools/peakrdl/script/generate_regblock.py
        ```

    === "`pip`"

        ``` bash
        .venv\Scripts\activate
        python tools/peakrdl/script/generate_regblock.py
        ```

VHDL source files for the register block are generated under the `hw/ip/regblock/rtl` folder.

The HTML report is generated under `tools/peakrdl/report/html/`, and the Markdown report is
written to `tools/peakrdl/report/markdown/regblock/regblock.md`.
