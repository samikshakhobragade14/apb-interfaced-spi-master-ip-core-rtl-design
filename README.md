# APB Interfaced SPI Master IP Core RTL Design

RTL design of an APB-interfaced SPI Master IP Core using Verilog HDL.

## 1. Project Overview

This project implements an APB-interfaced SPI Master IP Core using Verilog HDL.

The design integrates an AMBA APB interface with an SPI Master module to enable communication with SPI slave devices.

## 2. Project Objectives

- Design an SPI Master IP Core using Verilog HDL.
- Integrate the SPI Master with an APB interface.
- Develop modular RTL design components.
- Verify the design using Verilog testbenches.

## 3. RTL Design Modules

| Module | RTL File | Testbench |
|---|---|---|
| APB Interface | spi_apb_interface.v | spi_apb_slave_tb.v |
| Baud Generator | spi_baud_generator.v | spi_baud_generator_tb.v |
| SPI Core | spi_core.v | spi_core_tb.v |
| SPI Shifter | spi_shifter.v | spi_shifter_tb.v |
| Slave Select | spi_slave_select.v | spi_slave_select_tb.v |

## 4. Tools and Technologies

- Verilog HDL
- Xilinx Vivado
- ModelSim

## 5. Verification

The repository contains Verilog testbench files for simulation and functional verification of the design modules.

## 6. Simulation Results

Simulation waveforms and results can be added in this section.
