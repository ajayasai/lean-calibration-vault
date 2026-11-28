import Vault.Extracted
import Vault.Spec
import Vault.Checked

namespace Vault

private def muxRead (p : Plane) (a : BitVec 4) : Word :=
  let half := if a.extractLsb' 3 1 = 1 then p.extractLsb' 104 104 else p.extractLsb' 0 104
  let quarter := if a.extractLsb' 2 1 = 1 then half.extractLsb' 52 52 else half.extractLsb' 0 52
  let pair := if a.extractLsb' 1 1 = 1 then quarter.extractLsb' 26 26 else quarter.extractLsb' 0 26
  if a.extractLsb' 0 1 = 1 then pair.extractLsb' 13 13 else pair.extractLsb' 0 13

private theorem addresses (a : BitVec 4) :
    a = 0 ∨ a = 1 ∨ a = 2 ∨ a = 3 ∨ a = 4 ∨ a = 5 ∨ a = 6 ∨ a = 7 ∨ a = 8 ∨ a = 9 ∨ a = 10 ∨ a = 11 ∨ a = 12 ∨ a = 13 ∨ a = 14 ∨ a = 15 := by decide +revert

private theorem mux_reads_address (p : Plane) (a : BitVec 4) : muxRead p a = readAt p a := by
  rcases addresses a with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst a <;>
    simp [muxRead, readAt] <;> bv_checked

private theorem wire_eq (a b : BitVec n) : BitVec.ofBool (a == b) = 1 ↔ a = b := by
  by_cases h : a = b <;> simp [h, BitVec.ofBool]

private theorem operandA_mux (s : State) (i : Inputs) :
    operandA s i = decode (muxRead (if i.op = 1 then s.base_q else working s) i.addr_a) := by
  rw [mux_reads_address]; rfl

private theorem operandB_mux (s : State) (i : Inputs) :
    operandB s i = decode (muxRead (working s) i.addr_b) := by
  rw [mux_reads_address]; rfl

/-- All clock pins, 650 register D bits, 16 row addresses and every multi-output
    instance connection in the elaborated top implement the specified composition. -/
theorem wiring_refines (s : State) (i : Inputs) :
    Net.link encode decode eval queue row s i = step s i := by
  simp only [Net.link, step, packPlane, updateWord, acceptedAction, responseQueue,
    command, operandA_mux, operandB_mux, working, muxRead, readAt, wire_eq,
    BitVec.reduceToNat, Nat.reduceMul]

end Vault
