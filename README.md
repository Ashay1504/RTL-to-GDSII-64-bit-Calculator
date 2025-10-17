# RTL-to-GDSII-64-bit-Calculator
An end-to-end digital design and physical implementation of a 64-bit memory-mapped calculator using SystemVerilog and the Cadence EDA suite.
# Full-Flow RTL-to-GDSII Design of a 64-bit Calculator

This repository contains the complete design files and documentation for a memory-mapped 64-bit calculator, taken from initial RTL design in SystemVerilog through functional verification and final physical layout (GDSII). This project demonstrates a comprehensive, end-to-end VLSI design flow using industry-standard Cadence EDA tools.



## 📋 Project Overview

The core of this project is a 64-bit calculator capable of performing addition on two 32-bit operands fetched from SRAM. The system is architected with a modular design, managed by a finite state machine (FSM) that controls data flow between memory and the arithmetic logic unit (ALU). The project spans both the "front-end" (RTL design, verification) and "back-end" (physical design) stages of the chip design process.

---

## ✨ Key Features

* **Modular RTL Architecture:** The design is implemented in SystemVerilog and broken down into logical, reusable modules:
    * `adder32.sv`: A 32-bit adder created using a `generate` block.
    * `result_buffer.sv`: A 64-bit register to store and assemble the final result.
    * `controller.sv`: A multi-state FSM that orchestrates the entire operation.
    * `top_lvl.sv`: The top-level module that integrates all components and connects to memory.
* [cite_start]**FSM-Based Control Logic:** A robust finite state machine manages the operational sequence, including fetching operands from SRAM, directing data to the adder, storing intermediate results, and writing the final 64-bit value back to memory[cite: 26].
* **Memory-Mapped I/O:** The calculator interfaces directly with SRAM banks to read input operands and write final results, demonstrating a practical memory-mapped hardware architecture.

---

## 🔬 Verification

Functional correctness was validated through a rigorous verification process to ensure the design was bug-free before synthesis.

* [cite_start]**Testbench Simulation:** A comprehensive SystemVerilog testbench was used to simulate the design's behavior in **Cadence Xcelium**[cite: 27]. [cite_start]The simulation verified that the data written back to memory matched the expected output for all test cases[cite: 27].
* [cite_start]**Code Coverage Analysis:** The verification suite achieved **99.2% code coverage**[cite: 27], analyzed using **Verdi**, ensuring that nearly all lines of RTL code, logic branches, and state transitions were exercised and tested.

---

## 📐 Physical Design Flow (RTL-to-GDSII)

The verified RTL was taken through a complete physical design flow to create a final, manufacturable GDSII layout.

1.  [cite_start]**Synthesis:** The SystemVerilog RTL was synthesized into an optimized gate-level netlist using **Cadence Genus**[cite: 28].
2.  **Place & Route (PnR):** The netlist was implemented using **Cadence Innovus**, which included:
    * **Floorplanning:** Defining the chip's core area and I/O pad placement.
    * **Placement:** Placing standard cells optimally.
    * **Clock Tree Synthesis (CTS):** Building a balanced clock network to minimize skew.
    * **Routing:** Connecting the cells across metal layers.
3.  [cite_start]**Static Timing Analysis (STA):** **Cadence Tempus** was used to perform STA throughout the flow to identify and fix timing violations, ensuring the final design met its target clock frequency and was timing-closed[cite: 28].

---

## 🛠️ Tools & Languages

* **Languages:** SystemVerilog
* **EDA Tools:**
    * **Cadence Xcelium:** Functional Simulation
    * **Verdi:** Code Coverage & Debugging
    * **Cadence Genus:** Synthesis
    * **Cadence Innovus:** Place & Route
    * **Cadence Tempus:** Static Timing Analysis
