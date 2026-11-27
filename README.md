# Low-Power Multi-Clock Communication System — RTL to DFT ASIC Flow

A multi-clock digital system written in Verilog. It takes commands over UART, runs them on a Register File or an ALU, and sends the result back over UART. I took the design through the front half of the digital back-end flow: **RTL → Simulation → Lint → Synthesis → Formality → DFT (Scan Insertion) → Formality**.

## 🚀 Project Overview

`SYS_TOP` gets commands from a master (the testbench) on a serial UART line. The **SYS_CTRL** FSM decodes each command and either reads or writes the **Register File**, or starts an **ALU** operation. The result goes into an **asynchronous FIFO**, crosses into the UART clock domain, and **UART_TX** sends it back.

The design uses **two clock domains**:

| Domain | Clock | Blocks |
|--------|-------|--------|
| Clock Domain 1 | `REF_CLK` — 50 MHz | SYS_CTRL, RegFile, ALU, CLK_GATE |
| Clock Domain 2 | `UART_CLK` — 3.6864 MHz | UART_TX, UART_RX, PULSE_GEN, Clock Dividers |

Data and reset release cross between the domains through **RST_SYNC** (one per domain), **DATA_SYNC**, and **ASYNC_FIFO**.

## 🏗️ Architecture

```mermaid
flowchart LR
    RX_IN([UART_RX_IN]) --> UART_RX
    subgraph D2[UART_CLK domain]
        UART_RX
        UART_TX
        PULSE_GEN
        CLKDIV_RX[ClkDiv / CLKDIV_MUX<br/>RX_CLK]
        CLKDIV_TX[ClkDiv<br/>TX_CLK]
        RST2[RST_SYNC]
    end
    subgraph D1[REF_CLK domain]
        SYS_CTRL
        RegFile
        ALU
        CLK_GATE
        RST1[RST_SYNC]
    end
    UART_RX -- P_DATA / Data_Valid --> DATA_SYNC --> SYS_CTRL
    SYS_CTRL <--> RegFile
    SYS_CTRL --> ALU
    CLK_GATE -- ALU_CLK --> ALU
    RegFile -- REG0/REG1 operands --> ALU
    SYS_CTRL -- WR_DATA / WR_INC --> ASYNC_FIFO
    ASYNC_FIFO -- RD_DATA / EMPTY --> UART_TX
    UART_TX -- Busy --> PULSE_GEN -- RD_INC --> ASYNC_FIFO
    UART_TX --> TX_OUT([UART_TX_O])
```

### Functional Blocks

| Block | Function |
|-------|----------|
| **SYS_CTRL** | Main FSM. Decodes the received commands and controls RegFile, ALU, CLK_GATE, and writes the response into the FIFO |
| **RegFile** | 16 × 8-bit register file. `REG0`/`REG1` = ALU operands A/B, `REG2` = UART config (parity enable, parity type, prescale), `REG3` = clock-divider ratio |
| **ALU** | 14 operations: arithmetic, logic, compare, and shift |
| **CLK_GATE** | Latch-based clock gating, so the ALU only gets a clock when it is used |
| **UART_RX** | Deserialises frames, with parity and stop-bit error checking |
| **UART_TX** | Serialises the response bytes, with optional parity |
| **ASYNC_FIFO** | Dual-clock FIFO (8 × 8-bit) with Gray-coded pointers and 2-FF pointer synchronisers |
| **DATA_SYNC** | Multi-bit synchroniser (bus + enable pulse) from RX to REF_CLK |
| **RST_SYNC** | Asserts reset asynchronously and releases it synchronously, one per domain |
| **PULSE_GEN** | Turns the UART_TX `Busy` level into a one-cycle FIFO read pulse |
| **ClkDiv / CLKDIV_MUX** | Integer clock divider (even and odd ratios) for the TX and RX clocks |

## 📡 Top-Level Interface

| Port | Direction | Description |
|------|-----------|-------------|
| `REF_CLK` | Input | Reference clock, 50 MHz |
| `UART_CLK` | Input | UART clock, 3.6864 MHz |
| `RST_N` | Input | Active-low asynchronous reset |
| `UART_RX_IN` | Input | Serial command input |
| `UART_TX_O` | Output | Serial response output |
| `parity_error` | Output | UART_RX parity error flag |
| `framing_error` | Output | UART_RX stop-bit error flag |
| `scan_clk`, `scan_rst`, `test_mode`, `SE` | Input | DFT control (in `SYS_TOP_dft.v` only) |
| `SI[2:0]` / `SO[2:0]` | Input / Output | Scan-chain inputs / outputs (3 chains) |

## 🔄 Supported Commands

| Command | Frames | Description |
|---------|--------|-------------|
| `0xAA` — RF Write | `0xAA` → Address → Data | Write a byte to the RegFile |
| `0xBB` — RF Read | `0xBB` → Address | Read a register and send it back over UART |
| `0xCC` — ALU with operands | `0xCC` → A → B → ALU_FUN | Load operands into REG0/REG1, then run the ALU |
| `0xDD` — ALU without operands | `0xDD` → ALU_FUN | Run the ALU on the operands already stored |

**ALU operations:** ADD, SUB, MUL, DIV, AND, OR, NAND, NOR, XOR, XNOR, compare (A = B), compare (A > B), shift right (A >> 1), shift left (A << 1).

## 🧪 Simulation & Verification

The self-checking Verilog testbench (`RTL/SYS_TOP_TB/SYS_TOP_TB.v`) generates both clocks and sends every command as real UART frames. Its check tasks print PASS or FAIL for each scenario.

| Test Case | Function | Scenarios | Status |
|-----------|----------|-----------|--------|
| TC1 | Register File Write (`0xAA`) | 4 | ✅ PASS |
| TC2 | Register File Read (`0xBB`) | 4 | ✅ PASS |
| TC3 | ALU with operands (`0xCC`) | 4 | ✅ PASS |
| TC4 | ALU without operands (`0xDD`) | 4 | ✅ PASS |

All **16 scenarios passed** with no failures. Lint was done with **SpyGlass** (`LInting/moresimple.rpt`).

## ⚙️ Synthesis — Design Compiler

**Library:** TSMC 130 nm (`scmetro_tsmc_cl013g_rvt`), using SS / TT / FF corners.

**Constraints** (`Synthesis/cons.tcl`):
- Master clocks: `REF_CLK` (50 MHz) and `UART_CLK` (3.6864 MHz)
- Generated clocks: `ALU_CLK` (÷1 of REF_CLK), `RX_CLK` (÷1 of UART_CLK), `TX_CLK` (÷32 of UART_CLK)
- Clock uncertainty: 0.2 ns setup, 0.1 ns hold. Clock transition: 0.05 ns
- Asynchronous clock groups, plus `set_dont_touch_network` on all clocks
- I/O delays of 20 % of the clock period, buffer driving cells, and a 0.1 pF output load

**Results** (no errors, latches, or timing loops):

| Clock | Setup Slack (ns) | Hold Slack (ns) |
|-------|------------------|-----------------|
| ALU_CLK | 4.10 | 0.66 |
| REF_CLK | 16.58 | 0.38 |
| RX_CLK | 215.22 | 0.35 |
| TX_CLK | 6944.11 | 0.38 |
| UART_CLK | 268.73 | 0.38 |

| Metric | Post-Synthesis | Post-DFT |
|--------|----------------|----------|
| Total cell area | 21,793.66 µm² | 24,454.18 µm² |
| Total power | 0.214 mW | 0.114 mW |

## 🔍 DFT — Scan Insertion

- RTL prepared in `RTL/Top/SYS_TOP_dft.v`: scan ports added, and muxes placed on every clock and reset so `test_mode` selects `scan_clk` / `scan_rst`
- **3 scan chains**, multiplexed flip-flop style, with no clock mixing
- Full DFT flow: scan architecture → DFT signals → test protocol → pre-DFT DRC → preview → insert DFT → post-DFT DRC

| Metric | Result |
|--------|--------|
| Post-DFT DRC violations | **0** |
| Scan cells | **347 / 348** sequential cells (the only non-scan cell is the clock-gating latch) |
| Test coverage | **99.53 %** ✅ (target > 98 %) |
| `scan_clk` setup / hold slack | 48.48 ns / 0.40 ns |

## ✔️ Formal Verification — Formality

| Stage | Compare Points | Passing | Failing | Result |
|-------|----------------|---------|---------|--------|
| RTL vs post-synthesis netlist | 343 | 343 | 0 | ✅ **SUCCEEDED** |
| RTL vs post-DFT netlist | 343 | 343 | 0 | ✅ **SUCCEEDED** |

## 📁 Repository Structure

```
├── RTL/                      # Verilog source for every block
│   ├── Top/                  # SYS_TOP.v and SYS_TOP_dft.v (scan-ready top)
│   ├── SYS_TOP_TB/           # Self-checking testbench
│   ├── UART/  ALU/  RegFile/  SYS_CTRL/  ASYNC_FIFO/ ...
├── do_files/                 # QuestaSim run.do and wave.do
├── LInting/                  # SpyGlass lint report
├── Synthesis/                # DC script, constraints, netlist, SDC/SDF, reports
├── Formality_post_synth/     # Equivalence check: RTL vs synthesised netlist
├── DFT/                      # Scan insertion script, netlist, reports, coverage
└── Formality_post_dft/       # Equivalence check: RTL vs DFT netlist
```

## ▶️ How to Run

**Simulation (QuestaSim / ModelSim):**
```bash
cd do_files
vsim -do run.do
```

**Synthesis / DFT (Design Compiler):**
```bash
cd Synthesis && ./run_syn.sh
cd DFT && ./run_dft.sh
```

**Formality:**
```bash
cd Formality_post_synth && sh run_syn_fm.tcl
cd Formality_post_dft  && sh run_dft_fm.tcl
```

> The library paths in the TCL scripts point at the course VM setup. Update them to match your environment.

## 🛠️ Tools & Technologies

- **HDL:** Verilog
- **Simulation:** QuestaSim / ModelSim
- **Lint:** SpyGlass
- **Synthesis & DFT:** Synopsys Design Compiler (DFT Compiler)
- **Formal Equivalence:** Synopsys Formality
- **Technology:** TSMC 130 nm standard cells

## 👨‍💻 Author

**Abdalrhman Mohy Fahmy**
