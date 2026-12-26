 FPGA-Based Programmable Stepper Motor Motion IP

Verilog HDL | Nexys 4 DDR | Artix-7 | Xilinx Vivado 2023.2

1. Project Overview

This project implements a programmable stepper motor controller using Verilog HDL on the Digilent Nexys 4 DDR FPGA board (Artix-7 XC7A100T).

The controller uses a Pmod ENC rotary encoder for speed selection and direction control, and a PmodSTEP driver for stepper motor interfacing.

The design supports three selectable speed levels, gradual acceleration and deceleration, forward and reverse rotation, and an emergency-stop mechanism.

The complete design was simulated in Vivado and physically implemented and tested on the FPGA development board.

2. Hardware Components

- Digilent Nexys 4 DDR FPGA Board (Artix-7 XC7A100T)
- Pmod ENC – Rotary Encoder
- PmodSTEP – Stepper Motor Driver Interface
- Stepper Motor

 3. Software and Technologies

- Verilog HDL
- Xilinx Vivado Design Suite 2023.2
- RTL Design and Simulation
- FPGA Synthesis and Implementation

4. Functional Features

A. Encoder-Based Speed Control

The rotary encoder knob is used to select three motor speed levels.

- Speed Level 1
- Speed Level 2
- Speed Level 3

The controller supports gradual speed increase and decrease through acceleration and deceleration control.

B. Direction Control

The small slide switch on the Pmod ENC is used to select the motor direction.

- Forward rotation
- Reverse rotation

C. Emergency Stop

Pressing the rotary encoder pushbutton activates the emergency-stop function.

The controller stops the motor drive, and all four status LEDs turn OFF.

5. RTL Design Modules

Module - Function 
a. top_controller.v - Integrates the overall motor control system 
b. quadrature_decoder.v - Decodes rotary encoder signals 
c. motion_profile.v - Controls gradual acceleration and deceleration 
d. phase_seq.v - Generates the motor phase sequence 
e. step_timer.v - Controls step timing and speed 

6. Simulation and Verification

Individual Verilog testbenches were developed for module-level verification.

The following modules were simulated in Vivado:

- Top Controller
- Quadrature Decoder
- Motion Profile
- Step Timer
- Phase Sequencer

Simulation waveforms and results are included in the repository.

7. Physical FPGA Hardware Testing

The design was implemented and tested on the Nexys 4 DDR FPGA board.

The following hardware functions were verified:

- Three selectable motor speed levels.
- Gradual acceleration and deceleration.
- Forward and reverse motor rotation.
- Direction selection through the Pmod ENC slide switch.
- Emergency stop through the encoder pushbutton.

8. FPGA Implementation Metrics

Resource/ Parameter - Result 
a. Slice - LUTs - 304 
b. Slice Registers - Flip-flops - 174 
c. Slices - 141 
d. Block RAM - 0 
e. DSP Blocks - 0 
f. Bonded IOB - 14 
g. Clock Frequency - 100 MHz 
h. Worst Negative Slack (WNS) - +2.644 ns 
i. Worst Hold Slack (WHS) - +0.160 ns 
j. Total Negative Slack (TNS) - 0 ns 
k. Total Hold Slack (THS) - 0 ns 
l. DRC Violations - 0 

Power Analysis:Estimated total on-chip power was 0.101 W. The estimation confidence was reported as Low due to insufficient switching activity information.

9. Hardware Demonstration

The physical stepper motor operation was demonstrated on the Nexys 4 DDR FPGA board.

[Watch Hardware Demonstration](hardware_results.mp4)

10. Project Resources

- [RTL Source Code](RTL/)
- [Simulation Results](RTL/SIMULATION_RESULTS.pdf)
- [FPGA Constraints](constraint.xdc)
- [Hardware Demonstration Video](hardware_results.mp4)
- [Implementation Metrics and Results](Stepper_Motor_Controller_Metrics_and_Results.pdf)

11. Hardware Implementation and Results

The programmable stepper motor controller was successfully implemented and tested on the Digilent Nexys 4 DDR FPGA board.

Hardware Observations:

The following operations were verified during hardware testing:

a. Forward Rotation: The motor rotates in the forward direction.
b. Reverse Rotation: The motor rotates in the reverse direction.
c. Speed Control: Rotating the Pmod ENC rotary knob increases or decreases the motor speed across three selectable speed levels.
d. Emergency Stop: Pressing the rotary encoder pushbutton immediately stops the motor.
e. Direction Selection: The Pmod ENC slide switch is used to select between forward and reverse operating modes.

12. Simulation Results

The simulation results and verification report are available here:

[Simulation_Results/SIMULATION_RESULTS.pdf]

13. Project Documentation

The repository includes:

- Verilog RTL source files.
- Individual module testbenches.
- Vivado simulation results.
- FPGA implementation metrics and hardware verification report.
- Hardware demonstration video.

14. Future Enhancements

- Additional programmable speed levels.
- Enhanced motion-profile control.
- Further optimization of FPGA resource utilization.
- Improved timing constraint coverage.

15. Author

Bhavana

Project: FPGA-Based Programmable Stepper Motor Motion IP

Technologies: Verilog HDL | FPGA | RTL Design | Digital Design | Xilinx Vivado | Artix-7
