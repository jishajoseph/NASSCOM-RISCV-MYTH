# NASSCOM RISC-V Based MYTH Program



## Introduction



This repository documents my learning journey through the NASSCOM RISC-V based MYTH (Microprocessor for You in Thirty Hours) Program.



I will be updating this repository throughout the workshop with lecture notes, laboratory exercises, source code, simulation results, technical observations and hardware implementations.



## Objectives



- Understand RISC-V Instruction Set Architecture (ISA).

- Explore the RISC-V GNU compiler toolchain.

- Understand processor microarchitecture.

- Learn digital logic design using TL-Verilog.

- Develop hardware designs using MakerChip.

- Understand processor pipelining and hazard handling.

- Implement and simulate a pipelined RISC-V processor.



## Workshop Progress



| Day | Topic | Status |

|---|---|---|

| Day 1 | Introduction to RISC-V ISA and GNU Compiler Toolchain | Completed |

| Day 2 | Application Binary Interface and basic verification flow | Completed |

| Day 3 | Digital logic with TL-Verilog and MakerChip | Completed |

| Day 4 | Basic RISC-V CPU microarchitecture | Completed |

| Day 5 | Pipelined RISC-V CPU microarchitecture | Completed |



---



## Day 1 - Introduction to RISC-V ISA and GNU Compiler Toolchain

- [01 Introduction to RISCV](day1/01_Introduction_to_RISCV.md)
- [02 From Applications to Hardware](day1/02_From_Applications_to_Hardware.md)
- [03 Course Overview](day1/03_Course_Overview.md)
- [04 C Program Sum 1 to N](day1/04_C_Program_Sum_1_to_N.md)
- [05 RISCV GCC Compile and Disassemble](day1/05_RISCV_GCC_Compile_and_Disassemble.md)
- [06 Spike Simulation and Debug](day1/06_Spike_Simulation_and_Debug.md)
- [07 Unsigned Number Representation](day1/07_Unsigned_Number_Representation.md)
- [08 Signed Number Representation](day1/08_Signed_Number_Representation.md)
- [09 Signed and Unsigned Lab](day1/09_Signed_and_Unsigned_Lab.md)

---

## Day 2 - Application Binary Interface and Basic Verification Flow

- [10 Introduction to ABI](day2/10_Introduction_to_ABI.md)
- [11 Memory Allocation](day2/11_Memory_Allocation.md)
- [12 Load Add Store Instructions](day2/12_Load_Add_Store_Instructions.md)
- [13 Register ABI Names](day2/13_Register_ABI_Names.md)
- [14 Assembly Algorithm](day2/14_Assembly_Algorithm.md)
- [15 Assembly Function Call](day2/15_Assembly_Function_Call.md)
- [16 C Assembly Simulation](day2/16_C_Assembly_Simulation.md)
- [17 RISCV CPU Verification](day2/17_RISCV_CPU_Verification.md)

---

## Day 3 - Digital Logic with TL-Verilog and MakerChip

- [18 Introduction](day3/18_Introduction.md)
- [19 Logic Gates](day3/19_Logic_Gates.md)
- [20 Multiplexer and MakerChip](day3/20_Multiplexer_and_MakerChip.md)
- [21 Combinational Logic](day3/21_Combinational_Logic.md)
- [22 Sequential Logic](day3/22_Sequential_Logic.md)
- [23 Sequential Calculator](day3/23_Sequential_Calculator.md)
- [24 Timing](day3/24_Timing.md)
- [25 Pipelined Logic](day3/25_Pipelined_Logic.md)
- [26 Total Distance](day3/26_Total_Distance.md)
- [27 Calculator with Validity](day3/27_Calculator_with_Validity.md)

---

## Day 4 - Basic RISC-V CPU Microarchitecture

- [28 Single Cycle RISCV CPU](day4/28_Single_Cycle_RISCV_CPU.md)
- [29 Verilog Lab Part1](day4/29_Verilog_Lab_Part1.md)
- [30 Verilog Lab Part2](day4/30_Verilog_Lab_Part2.md)
- [31 Program Counter](day4/31_Program_Counter.md)
- [32 Instruction Fetch](day4/32_Instruction_Fetch.md)
- [33 Instruction Type Decode](day4/33_Instruction_Type_Decode.md)
- [34 Immediate Decode](day4/34_Immediate_Decode.md)
- [35 CPU Testbench](day4/35_CPU_Testbench.md)

---

## Day 5 - Pipelined RISC-V CPU Microarchitecture

- [36 Control and Data Hazards](day5/36_Control_and_Data_Hazards.md)
- [37 Complete ALU](day5/37_Complete_ALU.md)
- [38 Complete Decode and ALU](day5/38_Complete_Decode_and_ALU.md)
- [39 Load Store Instructions](day5/39_Load_Store_Instructions.md)
- [40 Load Data From Memory To Register File](day5/40_Load_Data_From_Memory_To_Register_File.md)
- [41 Jump Control Logic](day5/41_Jump_Control_Logic.md)
- [42 Workshop Wrap Up and Future Opportunities](day5/42_Workshop_Wrap_Up_and_Future_Opportunities.md)

---

## Tools and Technologies



- RISC-V GNU Toolchain

- Spike ISA Simulator

- Icarus Verilog

- TL-Verilog

- MakerChip IDE

- Linux



## Final Project — XDOTRELU4

[**View the complete custom instruction project**](project_custom_instruction/README.md)

Implemented a custom RISC-V instruction that performs four signed INT8 multiplications, sums the products and applies ReLU in a TL-Verilog processor prototype using Makerchip.

| Metric | Scalar RV32IM subset | XDOTRELU4 |
|---|---:|---:|
| Compute cycles | 24 | 1 |
| Total cycles including operand setup | 28 | 5 |
| Output | 16 | 16 |

The measured compute-cycle reduction is 95.83% and total-cycle reduction is 82.14% for this benchmark. These are simulation cycle counts, not measured physical execution time or FPGA timing results.

- [Instruction specification](project_custom_instruction/specification.md)
- [Functional verification and results](project_custom_instruction/results/verification.md)
- [Standard benchmark](project_custom_instruction/benchmarks/standard_rv32im_final_benchmark.tlv)
- [Custom benchmark](project_custom_instruction/benchmarks/custom_xdotrelu4_final_benchmark.tlv)

![Custom benchmark waveform](project_custom_instruction/images/custom_benchmark/custom_benchmark_instruction_count.png)

## Research Relevance



This workshop supports my doctoral research on RISC-V based hardware acceleration for video anomaly detection in autonomous security systems.



## Author



**Jisha Joseph**



PhD Research Scholar  

Rajagiri School of Engineering and Technology  

Kochi, Kerala, India



## Acknowledgements



NASSCOM, MYTH Program organizers, instructors and mentors.



## Repository Status



All five workshop days are completed, and the XDOTRELU4 final project has been submitted for evaluation. Further hardware evaluation is planned as an extension.



