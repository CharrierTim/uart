# Clock and Reset Manager Testcase Descriptions

There is no standalone VHDL testbench for the [Clock and Reset Manager](clk_rst_manager.md).
The FPGA integration bench exercises the reset request path through
[`test_bad_addr_alarm`](../../../dv/doc/testcases_top_fpga.md#testcase-06-test_bad_addr_alarm):
it checks whether a test register resets when invalid accesses meet or exceed the configured limit,
with reset generation disabled and enabled. This does not independently check the manager's
clock outputs or reset pulse timing.
