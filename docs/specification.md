# Calibration Vault · normative specification 1.0

A sensor engine must continue reading its published calibration table while a calibration sequencer experiments with updates. The sequencer can stage a candidate, open a second savepoint, test an alternate pair of coefficients, and discard or promote that work. An accepted outer commit publishes the whole table on a single edge. Readers and writers share a ready/valid command port. The integration arbitrates the producers before this port.

## Interface and timing

| Signal | Width | Definition |
| --- | ---: | --- |
| clk, rst | 1 each | Rising-edge clock and active-high synchronous reset |
| cmd_valid, cmd_ready | 1 each | The device accepts one command when both are high at an edge |
| rsp_valid, rsp_ready | 1 each | The receiver removes the oldest response when both are high at an edge |
| op | 3 | Command code below |
| addr_a, addr_b | 4 each | Row addresses from 0 through 15 |
| expect_a, expect_b | 8 each | Expected corrected payloads for CAS2 |
| value_a, value_b | 8 each | Replacement payloads for CAS2 |
| flip_mask | 13 | Physical bit positions toggled by the diagnostic FLIP command |
| rsp_data | 11 | Status in bits 10:8, returned data in bits 7:0 |

**R1 · Sampling and reset.** The specification admits all binary input combinations. Pins are sampled before the edge and the next state appears after it. There is no transparent response bypass. Reset suppresses both handshakes, drives zero response data immediately, and clears all 650 registered bits at the edge. Idle or stalled input pins may vary. A producer must keep a command pending until acceptance if it wants that command executed. At most one command can be accepted per edge.

**R2 · Physical representation.** Live, outer and inner are separate 16-row images. Each physical row is one extended-Hamming (13,8) word. The visible working image at depth 0, 1 or 2 is respectively live, outer or inner. Every push, pop and publish copies or clears whole raw codewords, including latent faults. The 624 storage bits, two depth bits, two FIFO count bits and two 11-bit FIFO slots are all the design state. In each packed image, row zero occupies bits 12:0.

**R3 · FIFO.** At legal counts 0–2, offer the old head as the response, or valid=0 and data=0 when empty. Remove the head on a handshake. Then, if space exists after that removal, assert cmd_ready and append exactly one result for an accepted command. Simultaneous pop and append at count two preserves the old second response as the new head. A full FIFO with a stalled receiver freezes command effects. Canonicalize each unused FIFO slot to zero at every edge. An illegal FIFO count of three suppresses both handshakes, drives zero data and clears the FIFO on that edge. Storage and depth hold during this recovery unless reset is asserted. Reset discards outstanding replies.

## Commands

**R4 · Execution.** An accepted command sees pre-edge storage and depth. Each accepted command, including an error, enqueues exactly one response. Bits outside the listed operands are ignored. An error preserves every storage image and the current depth. Status codes are OK=0, CORRECTED=1, UNCORRECTABLE=2, COMPARE_MISS=3, ILLEGAL=4 and ALIAS=5. Returned data defaults to zero.

| op | Command | Effect and result |
| ---: | --- | --- |
| 0 | READ_WORK | Decode working[A]. Return payload and its ECC status. Reading never rewrites storage. |
| 1 | READ_LIVE | Decode live[A] at all legal depths. Same response rules as READ_WORK. |
| 2 | PUSH | At depth 0 copy live to outer, or at depth 1 copy outer to inner. Increment depth. Depth 2 returns ILLEGAL. |
| 3 | COMMIT | At depth 2 copy inner to outer and clear inner. At depth 1 copy outer to live and clear outer. Decrement depth. Depth 0 returns ILLEGAL. |
| 4 | ABORT | At depth 1 or 2 clear the current working image and decrement depth. Its parent retains every bit. Depth 0 returns ILLEGAL. |
| 5 | CAS2 | Compare and replace two distinct rows of the working image as one transaction, according to R5. |
| 6 | FLIP | XOR working[A] with flip_mask. The operation changes raw bits before the next command and returns OK. Zero mask is legal. |
| 7 | SCRUB | Decode working[A]. A corrected result is re-encoded and written only to A. A clean result leaves A untouched. Return payload and ECC status. An uncorrectable word stays intact and returns status 2, data zero. |

Depth 3 is reserved. At this depth every accepted command returns ILLEGAL with zero data and preserves all physical images and depth. Reset restores valid operation. The diagnostic FLIP port models a controlled persistent storage upset. Spontaneous hardware faults are represented by an arbitrary initial state or by a sequence of such injections.

**R5 · Atomic compare-and-swap.** At legal depth, first reject identical addresses with ALIAS. Next decode both working words. An uncorrectable operand rejects the command with UNCORRECTABLE, even if the other operand mismatches. Next compare the corrected payloads to the respective expected bytes. Any mismatch returns COMPARE_MISS. On success, encode both replacement bytes and install them together, leaving all other rows and inactive images intact. Report CORRECTED if either old word required correction, otherwise OK. CAS2 always returns zero in the data field.

**R6 · ECC.** Physical positions 1–12 occupy bits 0–11. Positions 1, 2, 4 and 8 carry even Hamming parity. Fill positions 3, 5, 6, 7, 9, 10, 11 and 12 with payload bits 0–7. Bit 12 makes total parity even. XOR the indices of set bits among positions 1–12 to form syndrome S.

| Total parity | S | Read result |
| --- | --- | --- |
| Even | 0 | CLEAN / OK. Extract payload. |
| Odd | 0 | Overall parity-bit error. Return payload and CORRECTED. |
| Odd | 1–12 | Correct bit S−1 before extraction. Return CORRECTED. |
| Even | Nonzero | Return UNCORRECTABLE and zero data. |
| Odd | 13–15 | Return UNCORRECTABLE and zero data. |

The decoder must return the encoded payload after any one flip and must reject and suppress data after any two distinct flips, for every byte. The table defines the behavior of all other input words. It does not promise diagnosis of every three-bit or higher-order fault.

**R7 · Isolation and publication.** Accepted editing actions affect only the active plane. While an outer transaction is open, edits and inner commit or rollback preserve live. An inner abort exposes the exact old outer codewords; an outer abort exposes the exact old live codewords. A legal outer commit publishes every row from the same pre-edge outer image. A reset is a global cancellation boundary.

**R8 · Trace equivalence.** From any of the 2⁶⁵⁰ binary physical states, for any finite sequence of inputs, the extracted RTL must produce the same pre-edge pins and post-edge physical state as the independent specification at every edge. There is no fixed proof horizon.

## Acceptance example

Start after reset and drain responses. PUSH opens an outer snapshot. CAS2 at rows 2 and 9, expecting 00/00 and replacing with 11/22, succeeds. PUSH again. FLIP a single bit of inner row 2; READ_WORK returns 11 with CORRECTED and READ_LIVE returns 00 with OK. SCRUB repairs the inner codeword. ABORT returns to the outer image with 11/22 intact. COMMIT now publishes both bytes together. Every accepted operation contributes exactly one ordered reply even if the receiver stalls.

## Verification boundary

This is a fixed-size digital IP block for integration. The physical implementation uses registers and synchronous logic. The contract covers two-state behavior at sampled edges. SRAM macro mapping, analog behavior, metastability, power, timing closure and silicon qualification require separate work.
