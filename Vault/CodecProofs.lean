import Vault.Codec

namespace Vault
open Hamming

set_option maxHeartbeats 2000000
set_option maxRecDepth 20000

private theorem fold_linear (n : Nat) (x y : BitVec 13) :
    foldBits n (x ^^^ y) = foldBits n x ^^^ foldBits n y := by
  simp only [foldBits, BitVec.ushiftRight_xor_distrib]
  ac_rfl

private theorem parity_linear (x y : BitVec 13) :
    parity (x ^^^ y) = parity x ^^^ parity y := by
  simp only [parity, fold_linear, BitVec.extractLsb'_xor]

private theorem mask_linear (x y m : BitVec 13) :
    (x ^^^ y) &&& m = (x &&& m) ^^^ (y &&& m) := by
  apply BitVec.eq_of_getLsbD_eq
  intro j _
  simp only [BitVec.getLsbD_and, BitVec.getLsbD_xor]
  cases x.getLsbD j <;> cases y.getLsbD j <;> cases m.getLsbD j <;> rfl

private theorem syndrome_linear (x y : BitVec 13) :
    syndrome (x ^^^ y) = syndrome x ^^^ syndrome y := by
  simp only [syndrome, mask_linear, parity_linear, ← BitVec.xor_append]

private theorem payload_linear (x y : BitVec 13) :
    payload (x ^^^ y) = payload x ^^^ payload y := by
  simp only [payload, BitVec.extractLsb'_xor, ← BitVec.xor_append]

/-- The check matrix annihilates every encoded word, and bit placement preserves the byte. -/
private theorem encoder_check : ∀ d : BitVec 8,
    parity (encode d) = 0 ∧ syndrome (encode d) = 0 ∧ payload (encode d) = d := by
  decide

/-- The correction selected by the syndrome cancels a single error on payload bits. -/
private theorem single_pattern : ∀ j : BitVec 4, j < 13 →
    parity (bitMask j) = 1 ∧ syndrome (bitMask j) ≤ 12 ∧
    payload (bitMask j ^^^ bitMask (syndrome (bitMask j) - 1)) = 0 := by
  decide

/-- Every pair of distinct columns produces a nonzero syndrome and even parity. -/
private theorem double_pattern : ∀ j k : BitVec 4, j < 13 → k < 13 → j ≠ k →
    parity (bitMask j ^^^ bitMask k) = 0 ∧ syndrome (bitMask j ^^^ bitMask k) ≠ 0 := by
  decide

theorem clean_roundtrip (d : BitVec 8) : decode (encode d) = (d, 0) := by
  obtain ⟨hp, hs, hd⟩ := encoder_check d
  simp [decode, hp, hs, hd]

theorem single_bit_corrected (d : BitVec 8) (j : BitVec 4) (hj : j < 13) :
    decode (encode d ^^^ bitMask j) = (d, 1) := by
  obtain ⟨hp, hs, hd⟩ := encoder_check d
  obtain ⟨odd, bound, fixed⟩ := single_pattern j hj
  simp at bound fixed
  simp [decode, parity_linear, syndrome_linear, hp, hs, odd, bound,
    BitVec.xor_assoc, payload_linear (encode d), fixed, hd]

theorem double_bit_detected (d : BitVec 8) (j k : BitVec 4)
    (hj : j < 13) (hk : k < 13) (distinct : j ≠ k) :
    decode (encode d ^^^ bitMask j ^^^ bitMask k) = (0, 2) := by
  obtain ⟨hp, hs, _⟩ := encoder_check d
  obtain ⟨even, detected⟩ := double_pattern j k hj hk distinct
  rw [BitVec.xor_assoc]
  simp at detected
  simp [decode, parity_linear (encode d), syndrome_linear (encode d), hp, hs, even, detected]

end Vault
