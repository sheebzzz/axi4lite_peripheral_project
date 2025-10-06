# AXI4-Lite Peripheral Project

## Overview
This project implements a simple AXI4-Lite slave peripheral (LED/counter) to learn AXI protocol and handshake mechanism between master and slave.

## Features
- AXI4-Lite read/write channels (AR, AW, W, R, B)
- Handshake using VALID/READY
- Simple counter that increments when enabled
- Testbench to simulate read/write transactions

## Tools
- Verilog
- Xilinx Vivado

## How to Run
1. Open the project in Vivado.
2. Simulate axi4lite_peripheral_tb.v.
3. Observe the counter increment and AXI transactions.
