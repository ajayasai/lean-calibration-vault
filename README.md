# Calibration Vault

Calibration Vault is a synthesizable hardware block for a sensor that must keep using a consistent calibration table while another client tests updates. It stores **16 SECDED-protected coefficients in three physical images**. The live image serves published values. Two nested snapshots support experiments, rollback, and atomic publication. A compare-and-swap command checks two corrected values and either replaces both rows on one edge or preserves both. Responses retain command order under backpressure.

The repository includes the finalized pin-level contract, Verilog RTL, independent Lean specifications, and an executable sign-off flow. A public comparison found no open implementation of the complete contract as of 2026-11-28. [Specification and worked example](docs/specification.md) · [Execution plan and related designs](docs/plan.md)

## What Lean checks

| Obligation | Proof |
| --- | --- |
| An encoded byte reads back correctly; all 13 single-bit flips correct; all 78 distinct bit pairs detect and return zero | Universal codec properties plus equality with the extracted encoder and decoder on every physical input. [ECC](Vault/CodecProofs.lean) · [RTL refinement](Vault/CodecRefinement.lean) |
| Error priority, pair acceptance, and two-entry FIFO handling | The command decision and all seven FIFO outputs refine an independent list-based specification. [Control model](Vault/Control.lean) · [Control refinement](Vault/ControlRefinement.lean) |
| Snapshot isolation and atomic publication | The live 208-bit table remains unchanged at every prefix of an open transaction, through arbitrary nested edits, faults and stalls. A final outer abort restores the original table as the working view. An accepted outer commit publishes the complete staged image. [Isolation over RTL histories](Vault/IsolationTrace.lean) · [Transactions](Vault/Transactions.lean) |
| Integrated two-address updates and repair | Accepted CAS2 changes both target words together; alias, integrity and compare failures preserve all 624 storage bits. A single-bit FLIP followed by an accepted SCRUB restores the original working image and returns the corrected byte. [Pin-level transaction proofs](Vault/Atomic.lean) |
| Response conservation | Across any reset-free interval starting at a legal FIFO count, delivered replies followed by pending replies equal the original pending replies followed by accepted commands’ replies, in order. [Response trace](Vault/ResponseTrace.lean) |
| Exact whole-block behavior | The composition checks both read mux trees, all 16 row connections, every register input, and the output pins. For any initial state and any finite sequence of inputs, every sampled output and every post-edge register matches the independent model. [Wiring](Vault/Wiring.lean) · [Edge and trace refinement](Vault/Refinement.lean) |

There are **650 state bits and 59 sampled input bits** per edge, excluding the clock. The trace theorem has no depth limit. The FIFO conservation theorem starts after reset or at a legal FIFO count because the specified recovery from an illegal count discards that queue.

## Replay

Install Elan and Python 3.10 or later. Elan selects the pinned Lean 4.36.0 toolchain from this directory. The build downloads the pinned BVS Lean dependency. For the additional source-RTL simulation, install Icarus Verilog with both `iverilog` and `vvp` on PATH. [Lean installation](https://lean-lang.org/install/manual/)

**Windows PowerShell**

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe tools/verify.py --mutation
.\.venv\Scripts\python.exe tools/cosim.py
```

**Linux**

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python tools/verify.py --mutation
.venv/bin/python tools/cosim.py
```

The verifier re-elaborates the tracked Verilog with Yosys, compares the recovered transition against the checked-in Lean artifact, builds the proofs, and audits their transitive axioms. The optional mutation run introduces real RTL errors in temporary copies and requires concrete counterexamples and failed refinements. For intentional RTL changes, run the verifier with `--regenerate` and inspect the generated model diff. [Verifier](tools/verify.py) · [Generated circuit](Vault/Extracted.lean) · [Mutation tests](tools/mutations.py)

Icarus separately drives the source RTL with 4,583 edges from the independent Lean model, including nested transactions, full FIFO exchanges, every single-bit mask and every double-bit mask. It checks the pre-edge pins and all 650 post-edge register bits. The seed is `0xA17C936D`. [Stimulus](tests/Vectors.lean) · [Testbench](tests/tb.sv)

## RTL iteration and counterexamples

The first verified encoder computed overall parity from the 12 Hamming bits. Expanding those parity equations canceled two payload contributions and allowed the remaining six payload bits to feed a balanced XOR tree directly. The Yosys encoder netlist went from 25 XOR cells to 19, and the longest path to the overall parity output went from 15 XOR levels to 3. These are pre-mapping logic counts. The same encoder, decoder and whole-block proofs apply to the revised source.

| Fault introduced only for the experiment | Observable counterexample |
| --- | --- |
| Publish an inner commit directly to live | Starting with live=1, outer=2 and inner=4 in one row, the correct commit yields (1,4,0). The faulty row yields (4,4,0). |
| Route the newest reply to the head of a full FIFO during exchange | Popping 11 and appending 33 to [11,22] should leave [22,33]. The faulty FIFO leaves [33,33]. |
| Wire READ_LIVE to the working image | At depth one with live byte 17 and staged byte 34, a live read enqueues 34 in place of 17. |

Each experiment re-elaborates the altered Verilog, checks a concrete unequal observation in Lean, and requires failure in the relevant unchanged equivalence theorem. [Reproduction harness](tools/mutations.py)

## Trust and scope

The bridge from source Verilog to Lean trusts Yosys and the supported-cell semantics in the Python importer. The importer checks the exact module interfaces, positive-edge clock, all registered bits and the complete connected logic. It rejects extra state, unsupported cells and nonbinary constants. The independent Icarus run exercises that boundary through a second Verilog toolchain. [Importer](tools/import_rtl.py)

Lean checks the resulting proofs. The axiom audit admits only `propext`, `Classical.choice` and `Quot.sound` throughout all public project theorems. SAT is used for proof search where needed; the BVS library produces kernel-checked evidence. [Axiom audit](tools/audit.lean) · [Pinned BVS dependency](https://github.com/tejasvi/native-trust/tree/903d989f4b1057ab97c7ed5b7cd7bd78e4c3bc28/addons/bvs)

Sign-off covers synchronous, two-state behavior of the fixed controller and its register-backed memory. Downstream physical timing, analog fault rates, sensor integration and manufacturing are outside the contract.
