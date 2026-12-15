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
## @file    run_synthesis.tcl
## @version 1.5
## @brief   Synthesis script for Vivado
## @author  Timothee Charrier
## =====================================================================================================================
## REVISION HISTORY
##
## Version  Date        Author              Description
## -------  ----------  ------------------  ----------------------------------------------------------------------------
## 1.0      27/10/2025  Timothee Charrier   Initial release
## 1.1      05/01/2026  Timothee Charrier   Add VGA controller file.
## 1.2      09/01/2026  Timothee Charrier   Remove deprecated 'resync_slv' module and add open-logic library.
##                                          Add report_bus_skew command and report.
## 1.3      11/04/2026  Timothee Charrier   Add GIT_STATUS generic to the top entity.
## 1.4      24/05/2026  Timothee Charrier   Update VHDL source list with new regblock files and add FPGA_ID generic.
## 1.5      30/07/2026  Timothee Charrier   Improve error handling for missing files and git commands.
##                                          Add CLK_RST_MANAGER file.
## =====================================================================================================================


## =====================================================================================================================
# Variables
## =====================================================================================================================

# Names
set    PROJECT_NAME "uart"
set      TOP_ENTITY "TOP_FPGA"

# FPGA selection
set       FPGA_PART "xc7z020clg484-1"

# Target language and VHDL standard
set TARGET_LANGUAGE "VHDL"
set   VHDL_STANDARD "VHDL 2008"

# Paths
set     CURRENT_DIR [file normalize [pwd]]
set      SCRIPT_DIR [file dirname [file normalize [info script]]]
set         SYN_DIR [file normalize "${SCRIPT_DIR}/.."]
set        ROOT_DIR [file normalize "${SYN_DIR}/../.."]
set         HW_DIR  [file normalize "${ROOT_DIR}/hw"]
set     VENDOR_DIR  [file normalize "${HW_DIR}/vendor"]
set       IP_DIR    [file normalize "${HW_DIR}/ip"]
set     TOP_DIR     [file normalize "${HW_DIR}/top_fpga"]
set     PROJECT_DIR [file normalize "${SYN_DIR}/${PROJECT_NAME}"]
set CONSTRAINTS_DIR [file normalize "${SYN_DIR}/constraints"]
set     RESULTS_DIR [file normalize "${SYN_DIR}/results"]

# Constraint files
set     PINOUT_FILE [file normalize "${CONSTRAINTS_DIR}/pinout.xdc"]
set     TIMING_FILE [file normalize "${CONSTRAINTS_DIR}/timing.xdc"]

## =====================================================================================================================
# Create Project
## =====================================================================================================================

# Create project directory if it doesn't exist
file mkdir  $PROJECT_DIR
cd          $PROJECT_DIR

create_project -force $PROJECT_NAME $PROJECT_DIR -part $FPGA_PART

set_property target_language $TARGET_LANGUAGE [current_project]

## =====================================================================================================================
# Read IP cores
## =====================================================================================================================

set IP_XCI_FILE "${VENDOR_DIR}/xilinx/pll/clk_wiz_0.xci"

if {[file exists $IP_XCI_FILE]} {
    # Import IP into project
    import_ip $IP_XCI_FILE

    puts "Imported IP core: $IP_XCI_FILE"

    set_property GENERATE_SYNTH_CHECKPOINT false [get_files clk_wiz_0.xci]

    # Generate all target files
    generate_target all [get_files clk_wiz_0.xci]
} else {
    puts "ERROR: IP XCI file does not exist: $IP_XCI_FILE"
}

## =====================================================================================================================
# Add open-logic sources
## =====================================================================================================================

source $VENDOR_DIR/open-logic/tools/vivado/import_sources.tcl

## =====================================================================================================================
# Read VHDL files
## =====================================================================================================================

set VHDL_SOURCES [list \
    [list lib_rtl "$IP_DIR/clk_rst_manager/rtl/clk_rst_manager.vhd"  2008] \
    [list lib_rtl "$IP_DIR/regblock/rtl/reg_utils.vhd"               2008] \
    [list lib_rtl "$IP_DIR/regblock/rtl/regblock_pkg.vhd"            2008] \
    [list lib_rtl "$IP_DIR/regblock/rtl/regblock.vhd"                 2008] \
    [list lib_rtl "$IP_DIR/vga/rtl/vga_controller.vhd"                2008] \
    [list lib_rtl "$IP_DIR/uart/rtl/uart_rx.vhd"                      2008] \
    [list lib_rtl "$IP_DIR/uart/rtl/uart_tx.vhd"                      2008] \
    [list lib_rtl "$IP_DIR/uart/rtl/uart_axi_lite_bridge.vhd"         2008] \
    [list lib_rtl "$IP_DIR/spi/rtl/spi_master.vhd"                    2008] \
    [list lib_rtl "$TOP_DIR/rtl/top_fpga.vhd"                         2008] \
]

foreach source $VHDL_SOURCES {
    lassign $source lib file std

    # Verify file exists before reading it
    if {![file exists $file]} {
        puts "ERROR: File does not exist: $file"
        continue
    }

    # Read VHDL file with specified standard
    read_vhdl -vhdl2008 $file

    # Set library property
    set_property library $lib [get_files [file tail $file]]
}

## =====================================================================================================================
# Getting GIT STATUS and checking for uncommitted changes (1 if dirty, 0 if clean)
## =====================================================================================================================

set GIT_STATUS 1
if {[catch {exec git status --porcelain} git_status_porcelain]} {
    puts "WARNING: Git status is unavailable; marking the build status as unknown/dirty."
} else {
    if {$git_status_porcelain ne ""} {
        puts "WARNING: Uncommitted changes detected in the repository."
        puts "Uncommitted changes:\n$git_status_porcelain"
    }

    set GIT_STATUS [expr {$git_status_porcelain eq "" ? 0 : 1}]
}

## =====================================================================================================================
# Getting GIT ID for internal registers
## =====================================================================================================================

set GIT_ID "00000000"
if {[catch {exec git log -1 --pretty=%H} git_hash]} {
    puts "WARNING: Git revision is unavailable; using GIT_ID=$GIT_ID."
} else {
    set GIT_ID [string range $git_hash 0 7]
}

## =====================================================================================================================
# Getting FPGA ID for internal registers to current timestamp
## =====================================================================================================================

set fpga_id_timestamp [clock format [clock seconds] -format "%Y%m%d%H%M%S"]
set FPGA_ID           [string range $fpga_id_timestamp 0 7]

## =====================================================================================================================
# Set the generics for the top entity
## =====================================================================================================================

set_property generic [list G_GIT_ID=32'h$GIT_ID G_GIT_STATUS=1'b$GIT_STATUS G_FPGA_ID=32'h$FPGA_ID] [current_fileset]

## =====================================================================================================================
# Adding constraint
## =====================================================================================================================

proc add_constraint_file {xdc_file description} {
    if {![file exists $xdc_file]} {
        puts "ERROR: $description file does not exist: $xdc_file"
        return 0
    } else {
        read_xdc $xdc_file
        puts "Added $description constraints: $xdc_file"
        return 1
    }
}

add_constraint_file $PINOUT_FILE "pinout"
add_constraint_file $TIMING_FILE "timing"

## =====================================================================================================================
# Synthesis
## =====================================================================================================================

synth_design -top $TOP_ENTITY -part $FPGA_PART

# Create synthesis results directory if it doesn't exist
file mkdir "${RESULTS_DIR}/synth"

# Generate synthesis reports
report_timing_summary               -file "${RESULTS_DIR}/synth/${PROJECT_NAME}_timing_synth.rpt"
report_bus_skew                     -file "${RESULTS_DIR}/synth/${PROJECT_NAME}_bus_skew_synth.rpt"
report_utilization    -hierarchical -file "${RESULTS_DIR}/synth/${PROJECT_NAME}_utilization_hierarchical_synth.rpt"
report_utilization                  -file "${RESULTS_DIR}/synth/${PROJECT_NAME}_utilization_synth.rpt"

# Optimize
opt_design -directive "default"

## =====================================================================================================================
# Implementation
## =====================================================================================================================

# Placement
place_design -directive "default"

# Create implementation results directory if it doesn't exist
file mkdir "${RESULTS_DIR}/impl"

# Generate placement reports
report_utilization       -hierarchical -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_utilization_hierarchical_place.rpt"
report_utilization                     -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_utilization_place.rpt"
report_io                              -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_io.rpt"
report_control_sets      -verbose      -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_control_sets.rpt"
report_clock_utilization               -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_clock_utilization.rpt"

# Routing
route_design    -directive "default"
phys_opt_design -directive "default"

# Generate routing reports
report_timing_summary -no_header -no_detailed_paths
report_bus_skew                                     -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_bus_skew.rpt"
report_route_status                                 -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_route_status.rpt"
report_drc                                          -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_drc.rpt"
report_timing_summary -datasheet -max_paths 10      -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_timing.rpt"
report_power                                        -file "${RESULTS_DIR}/impl/${PROJECT_NAME}_power.rpt"

## =====================================================================================================================
# Bitstream generation
## =====================================================================================================================

write_bitstream -force "${RESULTS_DIR}/${PROJECT_NAME}.bit"

## =====================================================================================================================
# Move the .log generated to the result folder
## =====================================================================================================================

# Verify file exists before moving it
set vivado_log "${CURRENT_DIR}/vivado.log"
if {![file exists $vivado_log]} {
    puts "WARNING: Vivado log does not exist: $vivado_log"
} else {
    file rename -force $vivado_log "$RESULTS_DIR/${PROJECT_NAME}.log"
}
