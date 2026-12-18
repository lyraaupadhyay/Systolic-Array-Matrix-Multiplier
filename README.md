# 4×4 Systolic Array Matrix Multiplier

### RTL Design and Verification Using SystemVerilog | Xilinx Vivado

A parameterized **4×4 output-stationary systolic array** for matrix multiplication, implemented in SystemVerilog and functionally verified using Vivado XSim. The architecture uses distributed Processing Elements (PEs), pipelined operand forwarding, and local multiply-accumulate (MAC) operations to perform parallel matrix computation.

---

## Project Overview

Systolic arrays are specialized hardware architectures that exploit spatial and temporal parallelism to accelerate computationally intensive operations. They are widely used in digital signal processing, matrix multiplication, and AI/ML accelerators.

This project implements a 4×4 systolic array that computes the product of two 4×4 matrices:

\[
C=A\times B
\]

The design consists of 16 interconnected Processing Elements arranged in a two-dimensional grid. Matrix A operands propagate horizontally, while matrix B operands propagate vertically. Each PE performs a local multiply-accumulate operation and stores its partial result in an internal accumulator.

The architecture follows the **output-stationary dataflow**, in which partial sums remain within their respective PEs throughout the computation.

### Key Features

- 4×4 output-stationary systolic array architecture.
- 16 interconnected Processing Elements.
- Parameterized data width and accumulator width.
- Pipelined horizontal and vertical operand forwarding.
- Valid-signal-based MAC operation control.
- Local accumulation within each PE.
- Input skewing for operand synchronization.
- Self-checking SystemVerilog testbenches.
- Functional simulation using Vivado XSim.
- Modular and reusable RTL design.

---

## Architecture

### 1. Overall Architecture

The systolic array consists of 16 Processing Elements arranged in four rows and four columns.

Each PE receives:
- An activation/input operand from the left.
- A weight/input operand from the top.
- Valid signals associated with both operands.
- A local accumulator value.

Each PE performs:

\[
Acc_{i,j}\leftarrow Acc_{i,j}+(A_{i,k}\times B_{k,j})
\]

when both incoming valid signals are asserted.

The accumulated result remains stored locally in that PE.

### 2. Dataflow

The array uses the following data movement:

- **A operands:** Propagate horizontally from left to right.
- **B operands:** Propagate vertically from top to bottom.
- **Partial sums:** Remain stationary within their respective PEs.

Conceptual representation:

```text
             B0       B1       B2       B3
              |        |        |        |
              v        v        v        v
A0 -------> [PE00] -> [PE01] -> [PE02] -> [PE03]
              |        |        |        |
A1 -------> [PE10] -> [PE11] -> [PE12] -> [PE13]
              |        |        |        |
A2 -------> [PE20] -> [PE21] -> [PE22] -> [PE23]
              |        |        |        |
A3 -------> [PE30] -> [PE31] -> [PE32] -> [PE33]
```

The diagram illustrates the PE arrangement and the direction of operand propagation.

### 3. Processing Element

Each Processing Element implements a multiply-accumulate datapath.

Its primary operations are:

1. Receive operands from neighboring PEs or external inputs.
2. Register and forward operands to the next PE.
3. Forward the corresponding valid signals.
4. Multiply the incoming operands.
5. Accumulate the product when both operands are valid.
6. Retain the accumulated result locally.

The PE also supports synchronous reset and accumulator clearing.

### 4. Input Skewing

Input skewing is necessary to ensure that matching operands reach the same PE during the same clock cycle.

The injection schedule is:

\[
A(i,k)\rightarrow t=i+k
\]

\[
B(k,j)\rightarrow t=j+k
\]

Therefore, both operands arrive at PE(i,j) at:

\[
t=i+j+k
\]

This ensures that each PE receives the correct operand pairs for matrix multiplication.

For a 4×4 array, the final MAC operation occurs at PE(3,3) during cycle 9, using cycle indexing starting from zero.

---

## Design Specifications

| Parameter | Value |
|---|---|
| Architecture | 4×4 Systolic Array |
| Dataflow | Output-Stationary |
| Number of PEs | 16 |
| Input Data Width | 8 bits |
| Multiplication | 8-bit × 8-bit unsigned |
| Product Width | 16 bits |
| Accumulator Width | 20 bits |
| Clocking | Synchronous |
| Reset | Active-high synchronous |
| Simulation Tool | Vivado XSim |
| HDL | SystemVerilog |
| Development Tool | Xilinx Vivado 2025.2 |

The default configuration uses 8-bit unsigned operands and 20-bit accumulators.

---

## Verification and Simulation

The design is developed and verified incrementally, beginning with an individual Processing Element, followed by a 2×2 array and finally the complete 4×4 architecture.

### Verification Stages

| Module | Verification |
|---|---|
| Processing Element | Reset, accumulator clear, MAC operation, operand forwarding and valid-signal forwarding |
| 2×2 Systolic Array | Matrix multiplication and operand synchronization |
| 4×4 Systolic Array | Complete 4×4 matrix multiplication |
| Matrix Input Controller | Integration verification in progress |

### 4×4 Functional Verification

The following matrices were used for functional verification:

**Input Matrix A**

\[
A=
\begin{bmatrix}
1&2&3&4\\
5&6&7&8\\
9&10&11&12\\
13&14&15&16
\end{bmatrix}
\]

**Input Matrix B**

\[
B=
\begin{bmatrix}
1&2&3&4\\
5&6&7&8\\
9&10&11&12\\
13&14&15&16
\end{bmatrix}
\]

**Expected Output Matrix**

\[
C=A\times B=
\begin{bmatrix}
90&100&110&120\\
202&228&254&280\\
314&356&398&440\\
426&484&542&600
\end{bmatrix}
\]

### Simulation Results

The 4×4 array was tested using a self-checking SystemVerilog testbench.

**Verification result: 16 out of 16 output elements passed.**

```text
--- 4x4 SYSTOLIC ARRAY RESULTS ---

PASS: C[0][0] = 90
PASS: C[0][1] = 100
PASS: C[0][2] = 110
PASS: C[0][3] = 120

PASS: C[1][0] = 202
PASS: C[1][1] = 228
PASS: C[1][2] = 254
PASS: C[1][3] = 280

PASS: C[2][0] = 314
PASS: C[2][1] = 356
PASS: C[2][2] = 398
PASS: C[2][3] = 440

PASS: C[3][0] = 426
PASS: C[3][1] = 484
PASS: C[3][2] = 542
PASS: C[3][3] = 600

ALL 16 OUTPUTS PASSED.
```

This confirms functional correctness for the tested input matrices and verifies the operand alignment and accumulation behavior of the 4×4 array.

---

## Repository Structure

```text
Systolic-Array-Matrix-Multiplier/
│
├── rtl/
│   ├── processing_element.sv
│   ├── systolic_array_2x2.sv
│   ├── systolic_array_4x4.sv
│   └── systolic_array_controller.sv
│
├── tb/
│   ├── processing_element_tb.sv
│   ├── systolic_array_2x2_tb.sv
│   ├── systolic_array_4x4_tb.sv
│   └── systolic_array_controller_tb.sv
│
├── docs/
│   └── architecture.md
│
├── reports/
│   ├── simulation/
│   ├── synthesis/
│   ├── timing/
│   └── power/
│
├── .gitignore
└── README.md
```

*Note: The controller and its testbench are being integrated and verified. Files should be added to the repository as they are completed.*

---

## Tools and Technologies

- **SystemVerilog:** RTL design and testbench development.
- **Xilinx Vivado 2025.2:** Design elaboration, simulation and synthesis.
- **Vivado XSim:** Functional verification.
- **GitHub:** Source-code management and project documentation.

---

## How to Run the Project

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/Systolic-Array-Matrix-Multiplier.git
```

### 2. Open Vivado

Create a new RTL project in Vivado 2025.2.

### 3. Add Design Sources

Add the required files from the `rtl/` directory.

For the 4×4 array, include:

- `processing_element.sv`
- `systolic_array_4x4.sv`

### 4. Add Simulation Sources

Add the corresponding testbench from `tb/`.

For standalone 4×4 array verification, select:

```text
systolic_array_4x4_tb.sv
```

as the simulation top.

### 5. Run Behavioral Simulation

Navigate to:

```text
Flow Navigator → Simulation → Run Behavioral Simulation
```

Check the simulation console for the self-checking testbench results.

---

## Future Work

The project is being developed further to explore additional RTL design and hardware optimization concepts.

Planned improvements include:

- [ ] Complete matrix input controller integration.
- [ ] Controller-level verification using start, busy and done signals.
- [ ] Additional corner-case and randomized testbenches.
- [ ] Vivado RTL synthesis and resource utilization analysis.
- [ ] Static timing analysis and critical-path evaluation.
- [ ] Power estimation and analysis.
- [ ] Zero-skipping optimization to reduce unnecessary MAC operations.
- [ ] Performance and hardware-cost comparison between baseline and optimized architectures.

### Zero-Skipping Optimization

A planned optimization is to introduce zero-skipping, in which multiply-accumulate operations involving zero-valued operands are bypassed.

The optimized architecture will be compared against the baseline design in terms of:

- Number of active MAC operations.
- Switching activity.
- Estimated power consumption.
- Hardware overhead.
- Overall performance.

---

## Learning Outcomes

This project provides practical experience in:

- Designing modular and parameterized RTL architectures.
- Developing pipelined datapaths using SystemVerilog.
- Understanding systolic array dataflow and operand skewing.
- Implementing multiply-accumulate hardware.
- Designing and verifying interconnected processing elements.
- Writing self-checking testbenches.
- Using Vivado for RTL simulation and synthesis.
- Evaluating hardware architecture and optimization trade-offs.

---



*This project is developed as an RTL design and verification exercise. FPGA deployment is outside the current project scope.*
