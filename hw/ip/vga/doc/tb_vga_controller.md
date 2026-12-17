# VGA Controller Testcase Descriptions

There is no standalone VHDL testbench for the [VGA controller](vga_controller.md).
The FPGA integration testcase
[`test_vga`](../../../dv/doc/testcases_top_fpga.md#testcase-05-test_vga) checks the color-control
register, RGB output mapping, and horizontal and vertical synchronization timing.
