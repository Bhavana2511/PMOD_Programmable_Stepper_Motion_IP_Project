## =====================================================
## Nexys 4 DDR - Stepper Motor Controller
## Vivado 2023.2
## =====================================================

## 1. SYSTEM CLOCK - 100 MHz
set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk_pin [get_ports clk]

## FPGA Configuration Properties
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

## 2. RESET - Active LOW
set_property PACKAGE_PIN C12 [get_ports cpu_resetn]
set_property IOSTANDARD LVCMOS33 [get_ports cpu_resetn]

## 3. Pmod ENC - JB
## Rotary encoder A and B
set_property PACKAGE_PIN D14 [get_ports enc_a]
set_property PACKAGE_PIN F16 [get_ports enc_b]

## Encoder pushbutton
set_property PACKAGE_PIN G16 [get_ports enc_btn_n]

## Encoder slide switch
set_property PACKAGE_PIN H14 [get_ports enc_swt]

set_property IOSTANDARD LVCMOS33 [get_ports {enc_a enc_b enc_btn_n enc_swt}]

## 4. PmodSTEP - JA
## Motor driver control signals: SIG5-SIG8
## JA7  -> SIG5
## JA8  -> SIG6
## JA9  -> SIG7
## JA10 -> SIG8

set_property PACKAGE_PIN D17 [get_ports {coil[0]}]
set_property PACKAGE_PIN E17 [get_ports {coil[1]}]
set_property PACKAGE_PIN F18 [get_ports {coil[2]}]
set_property PACKAGE_PIN G18 [get_ports {coil[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {coil[0] coil[1] coil[2] coil[3]}]

## 5. ONBOARD LEDs
set_property PACKAGE_PIN H17 [get_ports {led[0]}]
set_property PACKAGE_PIN K15 [get_ports {led[1]}]
set_property PACKAGE_PIN J13 [get_ports {led[2]}]
set_property PACKAGE_PIN N14 [get_ports {led[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {led[0] led[1] led[2] led[3]}]

## =====================================================
## END OF XDC
## =====================================================
