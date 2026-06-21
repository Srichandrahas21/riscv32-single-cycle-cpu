# RV32I Single-Cycle CPU (Verilog)

A single-cycle RISC-V CPU implementing a subset of RV32I, written in Verilog and
verified with a self-checking testbench in Icarus Verilog.

**[Live project page →](https://srichandrahas21.github.io/riscv32-single-cycle-cpu/)**

![Single-cycle datapath](assets/datapath.svg)

## What it does

The CPU fetches an instruction, decodes it, executes it on the ALU, optionally
touches data memory, and writes a result back to the register file — all in one
clock cycle, which is the classic "single-cycle" RISC-V teaching architecture.

Currently supported:

| Opcode | Type | Instructions | Notes |
|---|---|---|---|
| `0110011` | R-type | `add`, `sub`, `and`, `or` | Two register operands through the ALU |
| `0000011` | I-type | `lw` | Register + immediate forms the address |
| `0100011` | S-type | `sw` | Register + immediate forms the address |
| `1100011` | B-type | `beq` | ALU subtracts; branches if the result is zero |

The ALU itself also implements `XOR`, `SLL`, `SRL`, and `SLT`, but those aren't
wired into the decoder yet — see [Roadmap](#roadmap).

## Repository structure

```
.
├── src/                    RTL source
│   ├── cpu_top.v           Top-level: instantiates and wires everything below
│   ├── control_unit.v      Opcode → control signal decoder
│   ├── alu.v                8-operation ALU with zero flag
│   ├── register_file.v     32 x 32-bit registers, x0 hardwired to zero
│   ├── instruction_memory.v 64 x 32-bit instruction ROM
│   └── data_memory.v       256 x 32-bit data RAM
├── sim/
│   └── tb_cpu_top.v        Self-checking testbench
├── docs/
│   └── index.html          GitHub Pages project page (this repo's site)
├── assets/
│   └── datapath.svg        Datapath diagram used above and on the site
└── LICENSE
```

## Running the simulation locally

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/):

```bash
# Debian/Ubuntu
sudo apt-get install iverilog

# macOS
brew install icarus-verilog
```

Then, from the repo root:

```bash
iverilog -o sim/build.out sim/tb_cpu_top.v src/*.v
vvp sim/build.out
```

Expected output:

```
========================================
RISC-V CPU SIMULATION COMPLETE
========================================
Register x1 (Loaded from RAM[0]): 10
Register x2 (Loaded from RAM[4]): 15
Register x3 (ALU Result of x1+x2): 25
RAM[8] (Result Stored back to RAM): 25
SUCCESS: CPU accurately processed Load, Add, and Store!
========================================
```

The testbench preloads `RAM[0]=10` and `RAM[1]=15`, then runs:

```asm
lw  x1, 0(x0)     # x1 = RAM[0]
lw  x2, 4(x0)     # x2 = RAM[4]
add x3, x1, x2    # x3 = x1 + x2
sw  x3, 8(x0)     # RAM[8] = x3
```

and asserts that `RAM[8] == 25`.

## Roadmap

- [x] Single-cycle datapath: fetch → decode → execute → memory → writeback
- [x] R-type ADD/SUB/AND/OR, I-type `lw`, S-type `sw`, B-type `beq`
- [x] Self-checking testbench
- [ ] Wire the remaining ALU ops (XOR, SLL, SRL, SLT) into the decoder
- [ ] I-type ALU immediates (`addi`, `andi`, `ori`, ...)
- [ ] More branches (`bne`, `blt`, `bge`) and `jal` / `jalr`
- [ ] Pipelining with hazard detection and forwarding

## License

MIT — see [LICENSE](LICENSE).
