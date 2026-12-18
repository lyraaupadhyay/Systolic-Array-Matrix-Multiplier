# 4×4 Systolic Array Matrix Multiplier

### RTL Design and Verification Using SystemVerilog | Xilinx Vivado 2025.2

A parameterized **4×4 Output-Stationary Systolic Array** for matrix multiplication, implemented using SystemVerilog and functionally verified through Vivado XSim.

The design consists of 16 interconnected Processing Elements (PEs), pipelined operand forwarding, and local Multiply-Accumulate (MAC) operations to perform parallel matrix computation.

---

## 1. Project Overview

Systolic arrays are specialized hardware architectures that exploit spatial and temporal parallelism to accelerate computationally intensive operations. They are widely used in digital signal processing, matrix multiplication, and AI/ML accelerators.

This project implements a 4×4 systolic array that computes the product of two 4×4 matrices:

$$
C=A\times B
$$

The architecture consists of 16 Processing Elements arranged in a two-dimensional grid.

- Matrix A operands propagate horizontally.
- Matrix B operands propagate vertically.
- Each PE performs a local multiply-accumulate operation.
- Partial sums remain stored locally within their respective PEs.

The design follows the **Output-Stationary Dataflow**, where partial sums remain inside their assigned PEs throughout computation.

### Key Features

- 4×4 Output-Stationary Systolic Array.
- 16 interconnected Processing Elements.
- Parameterized data width and accumulator width.
- Pipelined horizontal and vertical operand forwarding.
- Valid-signal-controlled MAC operations.
- Local accumulation within each PE.
- Input skewing for operand synchronization.
- Self-checking SystemVerilog testbenches.
- Functional simulation using Vivado XSim.
- Modular and reusable RTL architecture.

---

## 2. Architecture

### 2.1 Overall Architecture

The systolic array consists of 16 Processing Elements arranged in four rows and four columns.

Each PE receives:
- An operand from the left.
- An operand from the top.
- Corresponding valid signals.
- Its locally stored accumulator value.

Each PE performs the following operation:

$$
Acc_{i,j}=Acc_{i,j}+(A_{i,k}\times B_{k,j})
$$

The operation occurs only when both incoming valid signals are asserted.

### 2.2 Dataflow

The array uses the following data movement:

| Data | Direction | Behavior |
|---|---|---|
| A operands | Left to right | Propagate horizontally |
| B operands | Top to bottom | Propagate vertically |
| Partial sums | Stationary | Accumulate locally inside each PE |

Conceptual architecture:

```text
                B0          B1          B2          B3
                |           |           |           |
                v           v           v           v

A0 ---------> [PE00] ----> [PE01] ----> [PE02] ----> [PE03]
                |           |           |           |
                v           v           v           v

A1 ---------> [PE10] ----> [PE11] ----> [PE12] ----> [PE13]
                |           |           |           |
                v           v           v           v

A2 ---------> [PE20] ----> [PE21] ----> [PE22] ----> [PE23]
                |           |           |           |
                v           v           v           v

A3 ---------> [PE30] ----> [PE31] ----> [PE32] ----> [PE33]
```

### 2.3 Processing Element (PE)

Each Processing Element implements a Multiply-Accumulate datapath.

Its main operations are:

1. Receive operands from neighboring PEs or external inputs.
2. Register and forward operands to the next PE.
3. Forward corresponding valid signals.
4. Multiply incoming operands.
5. Accumulate the product when both operands are valid.
6. Retain the accumulated result locally.

The PE also supports synchronous reset and accumulator clearing.

### 2.4 Input Skewing

Input skewing is necessary to ensure that matching operands reach the same PE during the same clock cycle.

The injection schedule is:

**Matrix A:**

$$
A(i,k)\rightarrow t=i+k
$$

**Matrix B:**

$$
B(k,j)\rightarrow t=j+k
$$

Therefore, both operands arrive at PE(i,j) during:

$$
t=i+j+k
$$

This ensures that each PE receives the correct operand pair for every MAC operation.

For a 4×4 array, the final MAC operation occurs at PE(3,3) during cycle 9, using cycle indexing starting from zero.

---

## 3. Design Specifications

| Parameter | Value |
|---|---|
| Architecture | 4×4 Systolic Array |
| Dataflow | Output-Stationary |
| Number of PEs | 16 |
| Input Data Width | 8 bits |
| Operand Type | Unsigned |
| Multiplication | 8-bit × 8-bit |
| Product Width | 16 bits |
| Accumulator Width | 20 bits |
| Clocking | Synchronous |
| Reset | Active-high synchronous |
| HDL | SystemVerilog |
| Simulation Tool | Vivado XSim |
| Development Tool | Xilinx Vivado 2025.2 |

The default configuration uses 8-bit unsigned operands and 20-bit accumulators.

---

## 4. Verification and Simulation

The design is developed and verified incrementally, beginning with an individual Processing Element, followed by a 2×2 array and finally the complete 4×4 architecture.

### 4.1 Verification Stages

| Module | Verification |
|---|---|
| Processing Element | Reset, accumulator clear, MAC operation, operand forwarding and valid-signal forwarding |
| 2×2 Systolic Array | Matrix multiplication and operand synchronization |
| 4×4 Systolic Array | Complete 4×4 matrix multiplication |
| Matrix Input Controller | Integration verification in progress |

### 4.2 Test Matrices

The following matrices were used for functional verification.

**Input Matrix A**

$$
A=
\begin{bmatrix}
1 & 2 & 3 & 4\\
5 & 6 & 7 & 8\\
9 & 10 & 11 & 12\\
13 & 14 & 15 & 16
\end{bmatrix}
$$

**Input Matrix B**

$$
B=
\begin{bmatrix}
1 & 2 & 3 & 4\\
5 & 6 & 7 & 8\\
9 & 10 & 11 & 12\\
13 & 14 & 15 & 16
\end{bmatrix}
$$

**Expected Output Matrix**

$$
C=A\times B
$$

$$
C=
\begin{bmatrix}
90 & 100 & 110 & 120\\
202 & 228 & 254 & 280\\
314 & 356 & 398 & 440\\
426 & 484 & 542 & 600
\end{bmatrix}
$$

### 4.3 Simulation Results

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

This confirms functional correctness for the tested matrices and verifies operand alignment and accumulation behavior in the 4×4 array.

---


---

## 5. Tools and Technologies

| Tool / Language | Purpose |
|---|---|
| SystemVerilog | RTL design and testbench development |
| Xilinx Vivado 2025.2 | Design elaboration, simulation and synthesis |
| Vivado XSim | Functional verification |
| GitHub | Source-code management and documentation |

---



## 6. Future Work

The project is being developed further to explore additional RTL design and hardware optimization concepts.

- [ ] Complete matrix input controller integration.
- [ ] Controller-level verification using start, busy and done signals.
- [ ] Additional corner-case and randomized testbenches.
- [ ] Vivado RTL synthesis and resource utilization analysis.
- [ ] Static timing analysis and critical-path evaluation.
- [ ] Power estimation and analysis.
- [ ] Zero-skipping optimization.
- [ ] Performance and hardware-cost comparison between baseline and optimized architectures.

### Zero-Skipping Optimization

A planned optimization is to introduce zero-skipping, in which MAC operations involving zero-valued operands are bypassed.

The optimized architecture will be compared against the baseline design in terms of:

- Number of active MAC operations.
- Switching activity.
- Estimated power consumption.
- Hardware overhead.
- Overall performance.

---

## 9. Learning Outcomes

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



