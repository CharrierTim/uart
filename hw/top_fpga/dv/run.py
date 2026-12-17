"""VUnit test runner for the Top-level module."""
## =====================================================================================================================
##  MIT License
##
##  Copyright (c) 2026 Timothee Charrier
##
##  Permission is hereby granted, free of charge, to any person obtaining a copy
##  of this software and associated documentation files (the "Software"), to deal
##  in the Software without restriction, including without limitation the rights
##  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
##  copies of the Software, and to permit persons to whom the Software is
##  furnished to do so, subject to the following conditions:
##
##  The above copyright notice and this permission notice shall be included in all
##  copies or substantial portions of the Software.
##
##  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
##  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
##  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
##  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
##  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
##  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
##  SOFTWARE.
## =====================================================================================================================
## @project uart
## @file    run.py
## @version 2.6
## @brief   This module sets up the VUnit test environment, adds necessary source files, and runs the tests for the
##          Top-level module.
## @author  Timothee Charrier
## =====================================================================================================================
## REVISION HISTORY
##
## Version  Date        Author              Description
## -------  ----------  ------------------  ----------------------------------------------------------------------------
## 1.0      17/10/2025  Timothee Charrier   Initial release
## 2.0      12/01/2026  Timothee Charrier   Update entire interface
## 2.1      12/04/2026  Timothee Charrier   Add `vhdl_ls` file generation and minor fix
## 2.2      17/04/2026  Timothee Charrier   Add support for selecting simulator via command line and update coverage
##                                          collection implementation.
## 2.2      06/05/2026  Timothee Charrier   Add Questa or ModelSim support, fix `LIB_SRC` to `LIB_RTL`
## 2.3      10/05/2026  Timothee Charrier   Fix missing GHDL parser flag and add custom vhdl_ls.toml generation method
## 2.4      14/05/2026  Timothee Charrier   Update results directory to be at the same level as the testbench directory
## 2.5      19/05/2026  Timothee Charrier   Improved `Simulator` class removing coverage flags from this file
##          23/05/2026  Timothee Charrier   Fix `post_run` callback that should be called regardless of coverage being
##                                          enabled or not for output results merge.
##          24/05/2026  Timothee Charrier   Add support for a fast PLL model to quickly iterate without needing Vivado
##                                          PLL simulation files.
##          01/06/2026  Timothee Charrier   Rename `--fast_pll` flag to `--without_unisim`.
## 2.6      29/07/2026  Timothee Charrier   Apply changes from `setup_vunit.py` to improve portability.
##                                          Add new common library `common`.
##          14/08/2026                      Small update to use the new `VUnitProject` class.
## =====================================================================================================================

import sys
from pathlib import Path

from vunit.ui.library import Library

PRJ_ROOT: Path = Path(__file__).resolve().parents[3]
HW_ROOT: Path = PRJ_ROOT / "hw"
OPEN_LOGIC_ROOT: Path = HW_ROOT / "vendor" / "open-logic"
sys.path.insert(0, str(HW_ROOT / "dv" / "vunit"))
sys.path.insert(0, str(OPEN_LOGIC_ROOT / "sim"))

from setup_vunit import VUnitProject, create_vunit_cli  # noqa: E402

## =====================================================================================================================
# Define paths
## =====================================================================================================================

THIS_DIR: Path = Path(__file__).resolve().parent
TOP_ROOT: Path = HW_ROOT / "top_fpga"
COMMON_ROOT: Path = HW_ROOT / "dv" / "common"
MODELS_ROOT: Path = HW_ROOT / "dv" / "models"
REG_MAP_PKG: Path = HW_ROOT / "ip" / "regblock" / "dv" / "tb" / "tb_reg_map_pkg.vhd"

## =====================================================================================================================
# Parse command line arguments
## =====================================================================================================================

cli = create_vunit_cli()
args = cli.parse_args()

## =====================================================================================================================
# Set up VUnit environment
## =====================================================================================================================

project = VUnitProject.create(
    args=args,
    run_file_dir=THIS_DIR,
    add_random=False,
)
project.require_unisim()

# Open-logic libraries
OLO: Library = project.vu.add_library(library_name="olo")
OLO.add_source_files(pattern=OPEN_LOGIC_ROOT / "src" / "**" / "*.vhd")
OLO.add_source_files(pattern=OPEN_LOGIC_ROOT / "3rdParty/" / "en_cl_fix" / "hdl" / "*.vhd")
OLO.add_compile_option(name="nvc.a_flags", value=["--relaxed"])

# Add the source files to the library
LIB_RTL: Library = project.vu.add_library(library_name="lib_rtl")
LIB_RTL.add_source_files(pattern=HW_ROOT / "ip" / "**" / "rtl" / "*.vhd")
LIB_RTL.add_source_files(pattern=TOP_ROOT / "rtl" / "*.vhd")

if project.use_unisim:
    LIB_RTL.add_source_file(file_name=HW_ROOT / "vendor" / "xilinx" / "pll" / "clk_wiz_0_sim_netlist.vhd")
else:
    LIB_RTL.add_source_file(file_name=MODELS_ROOT / "pll" / "pll_fast_sim.vhd")

# Add the test library
LIB_BENCH: Library = project.vu.add_library(library_name="lib_bench")
LIB_BENCH.add_source_file(file_name=COMMON_ROOT / "tb_common_pkg.vhd")
LIB_BENCH.add_source_file(file_name=REG_MAP_PKG)
LIB_BENCH.add_source_files(pattern=MODELS_ROOT / "uart" / "*.vhd")
LIB_BENCH.add_source_files(pattern=MODELS_ROOT / "spi" / "*.vhd")
LIB_BENCH.add_source_files(pattern=THIS_DIR / "**" / "*.vhd")

## =====================================================================================================================
# Generate vhdl_ls configuration or run simulation
## =====================================================================================================================

project.execute(
    output_path=PRJ_ROOT,
    external_libraries=[(HW_ROOT / "ip" / "**" / "dv" / "tb" / "*.vhd", "lib_bench")],
)
