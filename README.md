# AMBA APB Subsystem with Verification Environment

## Project Description

This project implements a complete AMBA APB (Advanced Peripheral Bus) subsystem in SystemVerilog along with a basic verification environment. The design includes an APB master, address decoder, multiple APB slaves, and support for wait states using the PREADY signal. A verification environment consisting of a driver, monitor, scoreboard, and testbench is used to verify read and write transactions across multiple peripherals.

## System Architecture

The system consists of an APB master connected to multiple APB slaves through an address decoder. The decoder selects the appropriate slave based on the address range. Read data, ready, and error signals are multiplexed back to the master.

![APB_architecture](https://github.com/user-attachments/assets/664f9710-6222-4684-9558-ad2d768bae4e)

Architecture flow:
APB Master → Address Decoder → APB Slaves (RAM, GPIO)
Monitor → Scoreboard for verification

## Address Map

| Address Range   | Peripheral |
| --------------- | ---------- |
| 0x0000 – 0x0FFF | RAM        |
| 0x1000 – 0x1FFF | GPIO       |

## Features Implemented

* APB Master FSM implementation
* APB Slave RAM (memory-mapped)
* APB GPIO peripheral
* Address decoder for multiple slaves
* Read data multiplexing
* Ready signal multiplexing
* Wait-state support using PREADY
* Driver for transaction generation
* Monitor for bus activity observation
* Scoreboard for data verification
* Directed testbench for system verification

## Verification Environment

The verification environment follows a simple architecture:
Test → Driver → APB Master → APB Bus → Slaves
Monitor → Scoreboard

The scoreboard keeps a reference memory model and checks read data against expected values.

## Simulation

Simulation verifies:

* RAM read/write transactions
* GPIO register read/write
* Address decoding
* Wait-state handling
* Multiple slave operation

Simulation logs show monitor activity and scoreboard pass/fail messages for each transaction.

## Technologies Used

* SystemVerilog
* Vivado XSIM (Simulation)
* AMBA APB Protocol
