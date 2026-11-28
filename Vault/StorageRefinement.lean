import Vault.Storage
import Vault.Extracted


namespace Vault

set_option maxHeartbeats 8000000
set_option maxRecDepth 32768

/-- All three physical next-state words agree for every action, depth and pair of hits,
    including encodings the command controller suppresses. -/
theorem row_refines (b o i : BitVec 13) (d : BitVec 2) (act : BitVec 3)
    (ha hb : BitVec 1) (a v f r : BitVec 13) :
    Net.cal_row b o i d act ha hb a v f r = row b o i d act ha hb a v f r := by
  have bits : ∀ x : BitVec 1, x = 0 ∨ x = 1 := by decide
  have depths : ∀ x : BitVec 2, x = 0 ∨ x = 1 ∨ x = 2 ∨ x = 3 := by decide
  have actions : ∀ x : BitVec 3, x = 0 ∨ x = 1 ∨ x = 2 ∨ x = 3 ∨
      x = 4 ∨ x = 5 ∨ x = 6 ∨ x = 7 := by decide
  rcases depths d with h | h | h | h <;> subst d <;>
    rcases actions act with h | h | h | h | h | h | h | h <;> subst act <;>
    rcases bits ha with h | h <;> subst ha <;>
    rcases bits hb with h | h <;> subst hb <;> rfl

end Vault
