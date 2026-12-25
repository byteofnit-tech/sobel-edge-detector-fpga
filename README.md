<div align="center">

# Real-Time Hardware Sobel Edge Detector

**A 4-Stage Pipelined Image Processing Core in Synthesizable Verilog HDL**

![HDL](https://img.shields.io/badge/HDL-Verilog-blue?style=flat-square)
![Target FPGA](https://img.shields.io/badge/FPGA-Xilinx%20Artix--7%20(Basys%203)-red?style=flat-square)
![EDA Tool](https://img.shields.io/badge/EDA-Xilinx%20Vivado-orange?style=flat-square)
![Verification](https://img.shields.io/badge/Verification-Python%20Golden%20Model%20(0%20Errors)-brightgreen?style=flat-square)

</div>

---

## Overview

This repository implements a real-time, multiplier-free **Sobel Edge Detection Engine** targeting the **Xilinx Artix-7 (`xc7a35tcpg236-1` / Basys 3)** FPGA. Unlike sequential microcontroller implementations, this hardware architecture streams **1 pixel per clock cycle** with zero external frame buffer overhead and zero DSP multipliers.

---

## Visual Verification

The Verilog RTL output was verified bit-for-bit against a fixed-point Python Golden Reference Model across a 160×120 grayscale test image (**18,644 interior pixels checked, 0 mismatches**).

<!-- Drag and drop sobel_comparison.png here to display the side-by-side output -->

---

## Hardware Architecture & RTL Schematic

The design streams 8-bit grayscale pixels through a synchronized **5-cycle hardware pipeline** (2 hierarchical cells, 20 I/O ports, and 93 nets in Vivado Elaborated Design).

<div align="center">
  <img width="1336" height="822" alt="Vivado Elaborated RTL Schematic" src="https://github.com/user-attachments/assets/e36450ec-27ed-40d1-b6c5-62c4514fe3b1" />
</div>

### 1. 3-Row Line Buffer (`line_buffer.v`)
* Buffers two full image rows in on-chip memory (`lb0`, `lb1`) using simultaneous read-before-write non-blocking assignments.
* Shifts incoming pixels through a **3×3 sliding window** (`p00`–`p22`) on every clock cycle.
* Automatically suppresses invalid border pixels by de-asserting `out_valid` during the first two rows and first two columns of each line.

### 2. 4-Stage Pipelined Sobel Core (`sobel_core.v`)
* **Stage 1 (Shift-Add Kernel):** Computes positive and negative kernel halves using zero-cost bit-shifts (`<< 1`) instead of hardware multipliers.
* **Stage 2 (Signed Gradients):** Computes signed 11-bit horizontal ($G_x$) and vertical ($G_y$) gradients with zero overflow.
* **Stage 3 (Magnitude):** Approximates gradient magnitude using Manhattan distance ($\vert{}G_x\vert{} + \vert{}G_y\vert{}$) to avoid hardware square-root overhead.
* **Stage 4 (Thresholding):** Applies binary thresholding (`THRESHOLD = 100`) and aligns `out_valid` through a 4-bit shift register.

> Full block diagrams and fixed-point bit-width derivations are documented in [`docs/sobel_fpga_architecture.pdf`](docs/sobel_fpga_architecture.pdf).

---

## Functional Simulation Waveform

Full-frame behavioral simulation (`tb_sobel_top.v`) in Vivado Simulator streaming all 19,200 pixels (`0x4B00`) at **100 MHz**, confirming `err_count = 0` across the entire frame.

<div align="center">
  <img width="1795" height="877" alt="Vivado Behavioral Simulation Waveform" src="https://github.com/user-attachments/assets/5f65adb6-6386-41a2-98e0-1b6978429dbf" />
</div>

---

## Design Specifications

| Parameter | Specification |
| :--- | :--- |
| **Target FPGA** | Xilinx Artix-7 (`xc7a35tcpg236-1`) |
| **Target Clock** | 100 MHz (10.0 ns period) |
| **Image Resolution** | 160 × 120 (Parameterized via `IMG_WIDTH`) |
| **Throughput** | 1 pixel / clock cycle |
| **Pipeline Latency** | 5 clock cycles (1 Line Buffer + 4 Sobel Core) |
| **DSP Slices Used** | 0 (Multiplier-free shift-add architecture) |
| **Verification** | 18,644 / 18,644 pixels matched (0 errors) |

---
## Repository Structure

```text
sobel-edge-detector-fpga/
├── rtl/
│   ├── line_buffer.v       # 3-row line buffer & 3x3 sliding window generator
│   ├── sobel_core.v        # 4-stage pipelined Sobel gradient & threshold core
│   └── sobel_top.v         # Top-level integration wrapper
├── tb/
│   ├── tb_line_buffer.v    # Unit testbench for 3x3 window alignment
│   ├── tb_sobel_core.v     # Unit testbench for gradient & sign handling
│   └── tb_sobel_top.v      # Full-frame self-checking testbench (19,200 pixels)
├── contstraints/
│   └── timing.xdc          # 100 MHz (10 ns) target clock constraint
├── python/
│   ├── golden_model.py     # Generates input_image.hex & golden_sobel.hex
│   └── view_results.py     # Reconstructs verilog_output.hex into PNG comparison
└── images/
    ├── sobel_comparison.png
    └── sobel_fpga_architecture.pdf
```

---

## Simulation & Verification Workflow

### Prerequisites
* **Xilinx Vivado** (2020.2 or newer)
* **Python 3.x** with `numpy` and `matplotlib` (`pip install numpy matplotlib`)

### Step 1 — Generate Test Vectors & Golden Reference
Run the Python golden model to generate the 160×120 input image (`input_image.hex`) and expected edge output (`golden_sobel.hex`):
```bash
python python/golden_model.py
```

### Step 2 — Run Self-Checking Simulation in Vivado
1. Create a new RTL project in Vivado targeting **`xc7a35tcpg236-1`**.
2. Add `rtl/*.v` as **Design Sources**, `contstraints/timing.xdc` as **Constraints**, and `tb/tb_sobel_top.v` along with both `.hex` files as **Simulation Sources**.
3. Set `sobel_top` as the Design Top and `tb_sobel_top` as the Simulation Top.
4. Click **Run Behavioral Simulation**, then press **F3 (Run All)** to process all 19,200 pixels.
5. Verify the Tcl Console outputs: `FULL IMAGE PASSED: 18644 pixels matched Golden Model with 0 errors`.

### Step 3 — Reconstruct the Hardware Output Image
Copy the generated `verilog_output.hex` from your Vivado simulation directory (`*.sim/sim_1/behav/xsim/`) into the `python/` folder and run:
```bash
python python/view_results.py
```
This generates `sobel_comparison.png`, displaying the original input, Python golden model, and Verilog RTL output side by side.
