import Vault.Transactions
import Vault.ResponseTrace
import Vault.CodecProofs

namespace Vault

/-- Command acceptance expressed only using external pins. -/
def handshook (s : State) (i : Inputs) : Prop :=
  i.cmd_valid = 1 ∧ (step s i).2.cmd_ready = 1

private theorem queue_took (s : State) (i : Inputs) (h : handshook s i) :
    (responseQueue s i).1 = 1 :=
  (queue_handshake i.rst s.count_q s.head_q s.tail_q i.cmd_valid i.rsp_ready
    (command s i).2.2).2 h

private theorem next_depth_same (s : State) (i : Inputs)
    (hr : i.rst = 0) (same : (command s i).2.1 = s.depth_q) :
    (step s i).1.depth_q = s.depth_q := by simp [step, hr, same]

private theorem working_next_word (s : State) (i : Inputs) (j : BitVec 4)
    (hr : i.rst = 0) (hs : (step s i).1.depth_q = s.depth_q) :
    readAt (working (step s i).1) j = rowVisible (updateWord s i j).1
      (updateWord s i j).2.1 (updateWord s i j).2.2 s.depth_q := by
  unfold working
  rw [hs]
  by_cases h : s.depth_q = 1#2 <;> by_cases k : s.depth_q = 2#2 <;>
    simp [h, k, step, hr, rowVisible, read_pack]

private theorem depth_cases (s : State) (hd : s.depth_q ≠ 3) :
    s.depth_q = 0 ∨ s.depth_q = 1 ∨ s.depth_q = 2 := by
  have cs := (by decide : ∀ d : BitVec 2, d = 0 ∨ d = 1 ∨ d = 2 ∨ d = 3) s.depth_q
  rcases cs with h | h | h | h <;> simp_all

/-- This byte pair is sampled from the pre-edge working version. -/
def workingByte (s : State) (addr : BitVec 4) := decode (readAt (working s) addr)

abbrev casDue (s : State) (i : Inputs) : Prop :=
  (workingByte s i.addr_a).2 ≥ 2 ∨ (workingByte s i.addr_b).2 ≥ 2

abbrev casMismatch (s : State) (i : Inputs) : Prop :=
  (workingByte s i.addr_a).1 ≠ i.expect_a ∨ (workingByte s i.addr_b).1 ≠ i.expect_b

def casSuccessStatus (s : State) (i : Inputs) : BitVec 3 :=
  if (workingByte s i.addr_a).2 = 1 ∨ (workingByte s i.addr_b).2 = 1 then 1 else 0

def casFailureStatus (s : State) (i : Inputs) : BitVec 3 :=
  if i.addr_a = i.addr_b then 5 else if casDue s i then 2 else 3

private theorem bitOfEq (a b : BitVec 4) :
    BitVec.ofBool (a == b) = if a = b then 1 else 0 := by
  by_cases h : a = b
  · simp [h]
  · simp [beq_eq_false_iff_ne.mpr h, h]

private theorem cas_eval_view (s : State) (i : Inputs) (op : i.op = 5) :
    command s i = eval 5 s.depth_q (BitVec.ofBool (i.addr_a == i.addr_b))
      (workingByte s i.addr_a).1 (workingByte s i.addr_a).2
      (workingByte s i.addr_b).1 (workingByte s i.addr_b).2 i.expect_a i.expect_b := by
  simp [command, operandA, operandB, workingByte, op]

/-- Both named target words are replaced in one accepted edge. The formula for an
    arbitrary address also proves every untargeted working word remains bit-identical. -/
theorem cas_success_atomic (s : State) (i : Inputs)
    (op : i.op = 5) (hr : i.rst = 0) (hd : s.depth_q ≠ 3) (take : handshook s i)
    (distinct : i.addr_a ≠ i.addr_b) (ecc : ¬casDue s i)
    (matchA : (workingByte s i.addr_a).1 = i.expect_a)
    (matchB : (workingByte s i.addr_b).1 = i.expect_b) :
    (step s i).1.depth_q = s.depth_q ∧
    commandArrivals s i (step s i).2 = [casSuccessStatus s i ++ (0 : BitVec 8)] ∧
    ∀ j : BitVec 4, readAt (working (step s i).1) j =
      if i.addr_a = j then encode i.value_a
      else if i.addr_b = j then encode i.value_b else readAt (working s) j := by
  have chosen : command s i = decision 4 s.depth_q (casSuccessStatus s i) := by
    rw [cas_eval_view s i op]
    simp only [beq_eq_false_iff_ne.mpr distinct, BitVec.ofBool_false]
    rw [← matchA, ← matchB]
    exact cas_pair_success _ _ _ _ _ hd ecc
  have action : acceptedAction s i = 4 := by
    simp [acceptedAction, queue_took s i take, chosen, decision]
  have depth := next_depth_same s i hr (by simp [chosen, decision])
  refine ⟨depth, ?_, ?_⟩
  · simp [commandArrivals, take.1, take.2, chosen, decision]
  · intro j
    rw [working_next_word s i j hr depth]
    rcases depth_cases s hd with d | d | d <;>
      by_cases a : i.addr_a = j <;> by_cases b : i.addr_b = j <;>
      simp [updateWord, row, action, rowVisible, working, bitOfEq, d, a, b]

/-- Identity, integrity and comparison failures return the specified priority code
    and preserve every bit of all three physical planes, including latent ECC faults. -/
theorem cas_failure_atomic (s : State) (i : Inputs)
    (op : i.op = 5) (hr : i.rst = 0) (hd : s.depth_q ≠ 3) (take : handshook s i)
    (failure : i.addr_a = i.addr_b ∨ casDue s i ∨ casMismatch s i) :
    (step s i).1.depth_q = s.depth_q ∧
    commandArrivals s i (step s i).2 = [casFailureStatus s i ++ (0 : BitVec 8)] ∧
    (step s i).1.base_q = s.base_q ∧ (step s i).1.outer_q = s.outer_q ∧
      (step s i).1.inner_q = s.inner_q := by
  have chosen : command s i = decision 0 s.depth_q (casFailureStatus s i) := by
    rw [cas_eval_view s i op]
    by_cases alias : i.addr_a = i.addr_b
    · simpa [alias, casFailureStatus] using cas_alias s.depth_q
        (workingByte s i.addr_b).1 (workingByte s i.addr_b).2
        (workingByte s i.addr_b).1 (workingByte s i.addr_b).2 i.expect_a i.expect_b hd
    · simp only [beq_eq_false_iff_ne.mpr alias, BitVec.ofBool_false]
      by_cases due : casDue s i
      · simpa [casFailureStatus, alias, due] using
          cas_integrity_failure _ _ _ _ _ _ _ hd due
      · have miss : casMismatch s i := by rcases failure with h | h | h <;> simp_all
        simpa [casFailureStatus, alias, due] using
          cas_compare_failure _ _ _ _ _ _ _ hd due miss
  have action : acceptedAction s i = 0 := by
    simp [acceptedAction, queue_took s i take, chosen, decision]
  refine ⟨next_depth_same s i hr (by simp [chosen, decision]), ?_, hold_images s i hr action⟩
  simp [commandArrivals, take.1, take.2, chosen, decision]

private theorem maintenance_update (s : State) (i : Inputs) (j : BitVec 4)
    (hr : i.rst = 0) (hd : s.depth_q ≠ 3) (depth : (step s i).1.depth_q = s.depth_q)
    (maintenance : acceptedAction s i = 5 ∨ acceptedAction s i = 6) :
    readAt (working (step s i).1) j =
      if i.addr_a = j then
        if acceptedAction s i = 5 then readAt (working s) j ^^^ i.flip_mask
        else encode (operandA s i).1
      else readAt (working s) j := by
  rw [working_next_word s i j hr depth]
  rcases maintenance with act | act <;> rcases depth_cases s hd with d | d | d <;>
    by_cases a : i.addr_a = j <;>
    simp [updateWord, row, act, rowVisible, working, bitOfEq, d, a]

/-- An accepted diagnostic flip changes exactly its addressed working codeword. -/
theorem flip_working (s : State) (i : Inputs) (op : i.op = 6) (hr : i.rst = 0)
    (hd : s.depth_q ≠ 3) (take : handshook s i) :
    (step s i).1.depth_q = s.depth_q ∧ ∀ j : BitVec 4,
    readAt (working (step s i).1) j = if i.addr_a = j then
      readAt (working s) j ^^^ i.flip_mask else readAt (working s) j := by
  have valid : s.depth_q ≠ 3#2 := hd
  have chosen : command s i = decision 5 s.depth_q 0 := by simp [command, eval, valid, op]
  have action : acceptedAction s i = 5 := by
    simp [acceptedAction, queue_took s i take, chosen, decision]
  have depth := next_depth_same s i hr (by simp [chosen, decision])
  refine ⟨depth, fun j => ?_⟩
  simpa [action] using maintenance_update s i j hr hd depth (Or.inl action)

/-- Scrubbing any one-bit error reports the corrected byte and restores the exact
    encoded word in the same transaction. All other working words are preserved. -/
theorem scrub_repairs_single (s : State) (i : Inputs) (byte : BitVec 8) (k : BitVec 4)
    (op : i.op = 7) (hr : i.rst = 0) (hd : s.depth_q ≠ 3) (take : handshook s i)
    (bitInWord : k < 13)
    (fault : readAt (working s) i.addr_a = encode byte ^^^ Hamming.bitMask k) :
    commandArrivals s i (step s i).2 = [(1 : BitVec 3) ++ byte] ∧
    ∀ j : BitVec 4, readAt (working (step s i).1) j =
      if i.addr_a = j then encode byte else readAt (working s) j := by
  have decoded : operandA s i = (byte, 1) := by
    simp [operandA, op, fault, single_bit_corrected byte k bitInWord]
  have valid : s.depth_q ≠ 3#2 := hd
  have chosen : command s i = decision 6 s.depth_q 1 byte := by
    simp [command, eval, decoded, valid, op]
  have action : acceptedAction s i = 6 := by
    simp [acceptedAction, queue_took s i take, chosen, decision]
  have depth := next_depth_same s i hr (by simp [chosen, decision])
  refine ⟨by simp [commandArrivals, take.1, take.2, chosen, decision], fun j => ?_⟩
  simpa [action, decoded] using maintenance_update s i j hr hd depth (Or.inr action)

/-- Two accepted edges inject and repair a physical fault at the same logical address.
    The controller restores the initial working codeword of every row. -/
theorem flip_then_scrub (s : State) (f r : Inputs) (byte : BitVec 8) (k : BitVec 4)
    (hd : s.depth_q ≠ 3) (bitInWord : k < 13) (good : readAt (working s) f.addr_a = encode byte)
    (inject : f.op = 6) (hf : f.rst = 0) (fireF : handshook s f) (mask : f.flip_mask = Hamming.bitMask k)
    (repair : r.op = 7) (hr : r.rst = 0) (fireR : handshook (step s f).1 r) (same : r.addr_a = f.addr_a) :
    let mid := (step s f).1
    commandArrivals mid r (step mid r).2 = [(1 : BitVec 3) ++ byte] ∧
      ∀ j : BitVec 4, readAt (working (step mid r).1) j = readAt (working s) j := by
  obtain ⟨depth, flipped⟩ := flip_working s f inject hf hd fireF
  have raw : readAt (working (step s f).1) r.addr_a = encode byte ^^^ Hamming.bitMask k := by
    rw [same, flipped]
    simp [good, mask]
  obtain ⟨response, post⟩ := scrub_repairs_single (step s f).1 r byte k repair hr
    (by simpa [depth] using hd) fireR bitInWord raw
  refine ⟨response, fun j => ?_⟩
  rw [post, same]
  by_cases atTarget : f.addr_a = j
  · simpa [atTarget] using (atTarget ▸ good).symm
  · simp [atTarget, flipped j]

end Vault
