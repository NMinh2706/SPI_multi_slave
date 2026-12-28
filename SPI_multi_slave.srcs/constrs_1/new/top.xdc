## Clock 100 MHz
set_property -dict { PACKAGE_PIN E3  IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Reset: BTN0
set_property -dict { PACKAGE_PIN D9  IOSTANDARD LVCMOS33 } [get_ports btn_rst]

## Pmod JA
## JA1 = CS cam bien 0
set_property -dict { PACKAGE_PIN G13 IOSTANDARD LVCMOS33 } [get_ports { ja_cs_n[0] }]
## JA3 = MISO (SO cua ca 2 cam bien noi chung)
set_property -dict { PACKAGE_PIN A11 IOSTANDARD LVCMOS33 } [get_ports ja_miso]
## JA4 = SCLK (SCK cua ca 2 cam bien noi chung)
set_property -dict { PACKAGE_PIN D12 IOSTANDARD LVCMOS33 } [get_ports ja_sclk]
## JA7 = CS cam bien 1
set_property -dict { PACKAGE_PIN D13 IOSTANDARD LVCMOS33 } [get_ports { ja_cs_n[1] }]

## Cho phep dung debug hub (ILA)
set_property C_CLK_INPUT_FREQ_HZ 100000000 [get_debug_cores dbg_hub]