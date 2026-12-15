# Usage

## Prerequisites

- **Python**:  Version 3.10 or higher
- [**NVC**](https://github.com/nickg/nvc/releases/tag/r1.23.1): `Version r1.23.1`
- **Vivado**: `Version 2025.2`

Also tested with:

- [**NVC**](https://github.com/nickg/nvc/releases): `Version r1.18.2`, `Version r1.19.3` and `Version r1.20.1`,
  `Version r1.21.1`, `Version r1.22.0`, `Version r1.23.0`
- [**GHDL**](https://github.com/ghdl/ghdl/releases/tag/v6.0.0-rc2): `GHDL 6.0.0-rc2 (6.0.0.rc2.r0.gb981f25f3) [Dunoon edition]`
- **QuestaSim**: `Questa Altera Starter FPGA Edition-64 vsim 2025.2 Simulator 2025.05 May 31 2025`

## Installation

### 1. Clone the Repository

Clone the repo and initialize the submodules:

```bash
git clone --recursive https://github.com/CharrierTim/uart.git
cd uart
```

If you already cloned the repository without `--recursive`, initialize the submodules:

```bash
git submodule update --init --recursive
```

### 2. Set Up Python Environment

!!! bug
    `uv` requires version >= 0.11.15

    Without a higher or equal version, you may encounter an error with `VUnit`.
    See [this issue](https://github.com/astral-sh/uv/issues/9822) for more details.

Create a Python virtual environment and install the required dependencies:

=== "Linux/macOS"

    === "`uv`"

        ```bash
        uv venv
        ```

    === "`pip`"

        ```bash
        python3 -m venv .venv
        source .venv/bin/activate
        pip install .
        ```

=== "Windows"

    === "`uv`"

        ```bash
        uv venv
        ```

    === "`pip`"

        ```bash
        python -m venv .venv
        .venv\Scripts\activate
        pip install .
        ```

## Running Tests

!!! important
    Make sure to compile Unisim/Unifast libraries (e.g., `nvc --install vivado`).
    If Unisim/Unifast libraries are not found when running the tests, you can update the script `hw/top_fpga/dv/run.py`
    and update the line `simulator.add_library(library_name="unisim", library_path="your_path_to_unisim")`.

### Basic Test Execution

To run the top-level FPGA testbench:

=== "Linux/macOS"

    === "`uv`"

        ```bash
        uv run hw/top_fpga/dv/run.py --without_unisim
        ```

    === "`pip`"

        ```bash
        source .venv/bin/activate
        python3 hw/top_fpga/dv/run.py --without_unisim
        ```

=== "Windows"

    === "`uv`"

        ```bash
        uv run hw/top_fpga/dv/run.py --without_unisim
        ```

    === "`pip`"

        ```bash
        .venv\Scripts\activate
        python hw/top_fpga/dv/run.py --without_unisim
        ```

### Parallel Execution

Run testcases in parallel using multiple threads for faster execution:

=== "Linux/macOS"

    === "`uv`"

        ```bash
        uv run hw/top_fpga/dv/run.py -p0 --without_unisim
        ```

    === "`pip`"

        ```bash
        source .venv/bin/activate
        python3 hw/top_fpga/dv/run.py -p0 --without_unisim
        ```

=== "Windows"

    === "`uv`"

        ```bash
        uv run hw/top_fpga/dv/run.py -p0 --without_unisim
        ```

    === "`pip`"

        ```bash
        .venv\Scripts\activate
        python hw/top_fpga/dv/run.py -p0 --without_unisim
        ```

Where:

- `-p0`: Runs each testcase in a separate thread (auto-detects number of CPU cores)
- `-p<N>`: Runs with N parallel threads (e.g., `-p4` for 4 threads)

### Coverage Analysis

Enable code coverage collection and generate an HTML coverage report:

=== "Linux/macOS"

    === "`uv`"

        ```bash
        uv run hw/top_fpga/dv/run.py --coverage --without_unisim
        ```

    === "`pip`"

        ```bash
        source .venv/bin/activate
        python3 hw/top_fpga/dv/run.py --coverage --without_unisim
        ```

=== "Windows"

    === "`uv`"

        ```bash
        uv run hw/top_fpga/dv/run.py --coverage --without_unisim
        ```

    === "`pip`"

        ```bash
        .venv\Scripts\activate
        python hw/top_fpga/dv/run.py --coverage --without_unisim
        ```

The coverage report will be generated in the `vunit_out/coverage_report` folder.
Open `vunit_out/coverage_report/index.html` in your browser to view the results.

## Generating the bitstream

Run the following command from the project root:

```bash
vivado -mode batch -nojournal -source hw/syn/scripts/run_synthesis.tcl
```

## Additional Options

- `--vhdl-ls`: Generate a `vhdl_ls` configuration file for [vhdl_ls](https://github.com/VHDL-LS/rust_hdl_vscode)
    language server integration. The file will be generated in the project root as `vhdl_ls.toml`. This mode does not
    require a simulator, and simulator selection flags are accepted but ignored.

When Vivado Unisim sources are unavailable, both simulation and VHDL-LS generation require `--without-unisim` explicitly
to select the behavioral PLL model.

The script auto-detects the simulator (1. `nvc` or 2. `GHDL` or 3. `QuestaSim`/`ModelSim`) but you can also explicitly specify
the simulator to use:

- `--nvc`: Use `nvc` as the simulator.
- `--ghdl`: Use `GHDL` as the simulator.
- `--questa` or `--modelsim`: Use `QuestaSim`/`ModelSim` as the simulator.
- `--without-unisim`: Use a custom behavioral PLL model (faster simulation without needing Vivado pre-compiled libraries)

Run the following command to get more help with `VUnit` options:

=== "Linux/macOS"

    === "`uv`"

        ```bash
        uv run hw/top_fpga/dv/run.py --help
        ```

    === "`pip`"

        ```bash
        python3 hw/top_fpga/dv/run.py --help
        ```

=== "Windows"

    === "`uv`"

        ```bash
        uv run hw/top_fpga/dv/run.py --help
        ```

    === "`pip`"

        ```bash
        .venv\Scripts\activate
        python hw/top_fpga/dv/run.py --help
        ```

## Control and Status Register (CSR) Automation

The project uses [SystemRDL](https://github.com/systemrdl) standard to generate the AXI-Lite register block
using [PeakRDL-regblock-vhdl](https://peakrdl-regblock-vhdl.readthedocs.io/) for VHDL code generation.

The register description file is defined in `hw/ip/regblock/data/regblock.rdl`.

To generate the register block, run the following command in the `root` folder:

=== "Linux/macOS"

    === "`uv`"

        ```bash
        uv run tools/peakrdl/script/generate_regblock.py
        ```

    === "`pip`"

        ```bash
        source .venv/bin/activate
        python3 tools/peakrdl/script/generate_regblock.py
        ```

=== "Windows"

    === "`uv`"

        ```bash
    uv run tools/peakrdl/script/generate_regblock.py
    ```

    === "`pip`"

        ```bash
        .venv\Scripts\activate
        python tools/peakrdl/script/generate_regblock.py
        ```
    uv run tools/peakrdl/script/generate_regblock.py
    ```

VHDL source files for the register block are generated under the `hw/ip/regblock/rtl` folder.

An HTML and markdown documentation is generated under the `tools/peakrdl/report` folder.
