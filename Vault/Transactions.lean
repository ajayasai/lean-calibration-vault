import Vault.Spec
import Vault.Checked

namespace Vault

theorem pack_read (p : Plane) : packPlane (readAt p) = p := by
  simp only [packPlane, readAt]
  bv_checked

theorem read_pack (f : BitVec 4 → Word) (a : BitVec 4) : readAt (packPlane f) a = f a := by
  have cases4 : ∀ a : BitVec 4, a = 0 ∨ a = 1 ∨ a = 2 ∨ a = 3 ∨ a = 4 ∨ a = 5 ∨ a = 6 ∨ a = 7 ∨ a = 8 ∨ a = 9 ∨ a = 10 ∨ a = 11 ∨ a = 12 ∨ a = 13 ∨ a = 14 ∨ a = 15 := by decide
  rcases cases4 a with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst a <;>
    simp [readAt, packPlane] <;> bv_checked

private theorem pack_zero : packPlane (fun _ => 0#13) = 0#208 := by decide

theorem hold_images (s : State) (i : Inputs) (hr : i.rst = 0) (ha : acceptedAction s i = 0) :
    (step s i).1.base_q = s.base_q ∧ (step s i).1.outer_q = s.outer_q ∧
      (step s i).1.inner_q = s.inner_q := by
  simp only [step, updateWord, hr, ha, row_hold, pack_read,
    show (0 : BitVec 1) = 1 ↔ False by decide, ite_false, and_self]

theorem reset_edge (s : State) (i : Inputs) (hr : i.rst = 1) :
    step s i = (initial, ⟨0, 0, 0⟩) := by
  have q : responseQueue s i = (0, 0, 0, 0, 0, 0, 0) := by
    unfold responseQueue
    rw [hr, reset_queue]
  simp [step, q, hr, initial]

theorem stalled_full (s : State) (i : Inputs) (hr : i.rst = 0)
    (hc : s.count_q = 2) (stall : i.rsp_ready = 0) :
    step s i = (s, ⟨0, 1, s.head_q⟩) := by
  have q : responseQueue s i = (0, 1, s.head_q, 2, s.head_q, s.tail_q, 0) := by
    unfold responseQueue
    rw [hr, hc, stall, full_backpressure]
  have idle : acceptedAction s i = 0 := by simp [acceptedAction, q]
  simp only [step, updateWord, idle, row_hold, pack_read, q, hr,
    show (0 : BitVec 1) = 1 ↔ False by decide, ite_false]
  rw [← hc]

/-- Outer publication replaces all sixteen rows from one and the same pre-edge image. -/
theorem publish_table (s : State) (i : Inputs) (hr : i.rst = 0) (hd : s.depth_q = 1)
    (op : i.op = 3) (take : (responseQueue s i).1 = 1) :
    (step s i).1.base_q = s.outer_q ∧ (step s i).1.outer_q = 0 ∧
    (step s i).1.inner_q = s.inner_q ∧ (step s i).1.depth_q = 0 := by
  have c : command s i = decision 2 0 0 := by simp [command, eval, hd, op]
  have a : acceptedAction s i = 2 := by simp [acceptedAction, take, c, decision]
  simp [step, hr, take, c, decision, updateWord, a, hd, row, pack_read, pack_zero]

/-- A child commit becomes visible to its parent while the complete live table remains isolated. -/
theorem commit_child (s : State) (i : Inputs) (hr : i.rst = 0) (hd : s.depth_q = 2)
    (op : i.op = 3) (take : (responseQueue s i).1 = 1) :
    (step s i).1.base_q = s.base_q ∧ (step s i).1.outer_q = s.inner_q ∧
    (step s i).1.inner_q = 0 ∧ (step s i).1.depth_q = 1 := by
  have c : command s i = decision 2 1 0 := by simp [command, eval, hd, op]
  have a : acceptedAction s i = 2 := by simp [acceptedAction, take, c, decision]
  simp [step, hr, take, c, decision, updateWord, a, hd, row, pack_read, pack_zero]

/-- Dropping an inner transaction exposes the *unmodified raw* parent, including latent faults. -/
theorem abort_child (s : State) (i : Inputs) (hr : i.rst = 0) (hd : s.depth_q = 2)
    (op : i.op = 4) (take : (responseQueue s i).1 = 1) :
    (step s i).1.base_q = s.base_q ∧ (step s i).1.outer_q = s.outer_q ∧
    (step s i).1.inner_q = 0 ∧ (step s i).1.depth_q = 1 := by
  have c : command s i = decision 3 1 0 := by simp [command, eval, hd, op]
  have a : acceptedAction s i = 3 := by simp [acceptedAction, take, c, decision]
  simp [step, hr, take, c, decision, updateWord, a, hd, row, pack_read, pack_zero]

/-- Across one speculative edge only an accepted outer commit may change the live table. -/
theorem live_isolated (s : State) (i : Inputs) (hr : i.rst = 0)
    (depth : s.depth_q = 1 ∨ s.depth_q = 2)
    (keep : ¬(s.depth_q = 1 ∧ acceptedAction s i = 2)) : (step s i).1.base_q = s.base_q := by
  have unchanged (j : BitVec 4) : (updateWord s i j).1 = readAt s.base_q j := by
    rcases depth with hd | hd <;>
      by_cases push : acceptedAction s i = 1 <;> by_cases commit : acceptedAction s i = 2 <;>
      by_cases abort : acceptedAction s i = 3 <;> simp_all [updateWord, row]
  simpa only [step, hr, show (0 : BitVec 1) = 1 ↔ False by decide, ite_false, unchanged]
    using pack_read s.base_q

end Vault
