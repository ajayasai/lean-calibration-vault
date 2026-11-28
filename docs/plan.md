# Execution and sign-off plan

| Stage | Artifact or exit condition |
| --- | --- |
| Select a requirement | Record the closest open designs and bound the novelty claim. |
| Freeze the contract | Describe every opcode, priority, edge, physical bit and invalid encoding. |
| Implement separate models | Independently implement the codec, command decision, FIFO, snapshot row and integrated top in Verilog and Lean. |
| Recover the actual circuit | Elaborate the checked-in RTL with Yosys. Translate each leaf and the top-level wiring and registers to typed Lean terms. Fail on unsupported semantics or unexpected state. |
| Prove locally, then compose | Prove each leaf implements its contract for arbitrary inputs. Check the mux tree, address packing, all sixteen instances, reset and all register inputs. Lift one-edge refinement by induction. |
| Challenge the result | Test directed and fixed-seed traces against source RTL in Icarus. Introduce deliberate faults into isolated copies and require concrete witnesses and proof failures. |
| Publish and replay | Push a private GitHub repository. Require a clean Linux run, including model regeneration, proof dependency audit, mutations and simulation. |

## Why this requirement

OpenTitan documents an ECC-protected SRAM controller, and Caliptra documents an ECC-protected mailbox memory. LogTM research describes nested transactions and rollback. These sources cover the underlying techniques. None of the reviewed designs documents the full fixed calibration interface with simultaneous live/working views, raw-word nested snapshots, atomic two-row comparison using corrected operands, persistent diagnostic faults, active-view scrub and elastic ordered replies. A public search on 2026-11-28 found no matching open-source implementation. Unindexed and private designs are outside the search. [OpenTitan SRAM controller](https://opentitan.org/book/hw/ip/sram_ctrl/doc/theory_of_operation.html) · [Caliptra integration specification](https://github.com/chipsalliance/caliptra-rtl/blob/main/docs/CaliptraIntegrationSpecification.md) · [Nested LogTM](https://doi.org/10.1145/1168917.1168902)

The closest open coefficient-bank example found was an AXI-stream FIR accelerator with a shadow coefficient bank and atomic publication at a frame boundary. Its published interface addresses coefficient reload for a filter. It does not describe the two nested snapshots, fault-preserving rollback, two-address CAS and active-view ECC repair specified here. A commercial FIR guide also documents loading an unused coefficient bank before selecting it. [Open FIR RTL](https://github.com/AbhijeetJ-512/axis-fir-accel) · [Intel FIR II guide](https://www.intel.com/programmable/technical-pdfs/683208.pdf)

Public GitHub repository searches on 2026-11-28 returned zero README matches for `calibration SECDED savepoint` with either Verilog or SystemVerilog as the primary language. A VHDL README search for `"calibration" "compare-and-swap" "scrub"` also returned zero. These keyword checks supplement the architectural comparisons and have limited recall.

The previous reservation controller had 42 bits of state, and its core proof concerned allocation and bounded arbitration. This project has 650 state bits and must relate error-correcting codewords, three versions of a table, atomic updates, and command/response histories. Separate proofs for each component keep the integration theorem tractable.
