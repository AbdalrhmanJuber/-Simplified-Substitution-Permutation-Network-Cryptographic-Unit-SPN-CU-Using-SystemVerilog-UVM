# 🧩 Design and Verification of a Simplified Substitution-Permutation Network Cryptographic Unit (SPN-CU)


---

## 📘 Project Overview

This project involves the **design and verification** of a **Simplified Substitution–Permutation Network Cryptographic Unit (SPN-CU)** using **SystemVerilog** and the **UVM (Universal Verification Methodology)** framework.

The SPN-CU implements a **three-round block cipher** capable of both **encryption** and **decryption**, operating on a **16-bit data block** with a **32-bit symmetric key**.  
The design follows the structure of a substitution–permutation network, commonly used in symmetric cryptographic systems such as AES.

---

## 🎯 Objectives

- ✅ SPN-CU RTL design using SystemVerilog  
- ✅ Comprehensive UVM-based verification environment  
- ✅ Golden reference model implementation  
- ✅ Report including design, verification plan, and coverage analysis  

---

## ⚙️ SPN-CU Specifications

### 🔹 Inputs

| Signal | Width | Description |
|:-------|:------:|:------------|
| `clk` | 1 | Clock signal |
| `rst` | 1 | Active-high synchronous reset |
| `opcode` | 2 | 00: No operation, 01: Encrypt, 10: Decrypt, 11: Undefined |
| `data_in` | 16 | Input data block (plaintext or ciphertext) |
| `secret_key` | 32 | Symmetric secret key |

### 🔹 Outputs

| Signal | Width | Description |
|:-------|:------:|:------------|
| `data_out` | 16 | Output data block (ciphertext or plaintext) |
| `valid` | 2 | 00: No valid output, 01: Successful encryption, 10: Successful decryption, 11: Internal error |

---

## 🔄 SPN Round Structure

Each round includes three main operations:

### 1️⃣ Round Key Mixing
Round keys are derived from the 32-bit key as follows:

| Round | Round Key Formula |
|:------|:-------------------|
| 0 | `secret_key[7:0]` concatenated with `secret_key[16:23]` |
| 1 | `secret_key[15:0]` |
| 2 | `secret_key[7:0]` concatenated with `secret_key[31:24]` |

Each round’s input block is XORed with the corresponding round key.

---

### 2️⃣ Substitution Layer (S-Box)

| Input | Output | Input | Output |
|:------|:-------|:------|:-------|
| 0000 | 1010 | 1000 | 0001 |
| 0001 | 0101 | 1001 | 0000 |
| 0010 | 1000 | 1010 | 1011 |
| 0011 | 0010 | 1011 | 1001 |
| 0100 | 0110 | 1100 | 1111 |
| 0101 | 1100 | 1101 | 1101 |
| 0110 | 0100 | 1110 | 0111 |
| 0111 | 0011 | 1111 | 1110 |

---

### 3️⃣ Permutation Layer (P-Box)

For simplicity, the permutation layer **rotates the data left by 2 bytes**.

---

## 🧪 Verification Environment (UVM)

The verification environment is implemented using **Universal Verification Methodology (UVM)** and includes:

- **Driver:** Drives transactions to the DUT using a virtual interface.  
- **Sequencer & Sequences:** Generate stimulus and test scenarios.  
- **Monitor:** Captures DUT output and sends data to the scoreboard.  
- **Scoreboard:** Compares DUT results with the golden reference model.  
- **Coverage Collector:** Tracks code and functional coverage.  

---

## 📄 Project Deliverables

1. **RTL Design:** SystemVerilog source files for SPN-CU  
2. **UVM Testbench:** Full verification environment and tests  
3. **Golden Reference Model:** Behavioral function for validation  
4. **Final Report:**  
   - Design & implementation details  
   - Verification plan and methodology  
   - Simulation waveforms and logs  
   - Coverage summary  

---


---

## 📂 Repository Structure

