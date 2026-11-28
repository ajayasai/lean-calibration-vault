import Vault.Transactions
import Vault.ResponseTrace
import Vault.Refinement

namespace Vault

abbrev Edge := State → Inputs → State × Pins

def depthOpen (s : State) : Prop := s.depth_q = 1 ∨ s.depth_q = 2

/-- Only an external handshake on an outer COMMIT or ABORT closes this epoch. -/
def outerClose (edge : Edge) (s : State) (i : Inputs) : Prop :=
  s.depth_q = 1 ∧ (i.op = 3 ∨ i.op = 4) ∧ i.cmd_valid = 1 ∧ (edge s i).2.cmd_ready = 1

/-- The environment excludes reset and an actual outer close. It need not keep depth open. -/
def epochInputs (edge : Edge) (s : State) : List Inputs → Prop
  | [] => True
  | i :: rest => i.rst = 0 ∧ ¬ outerClose edge s i ∧ epochInputs edge (edge s i).1 rest

def afterInputs (edge : Edge) (s : State) (traffic : List Inputs) : State :=
  traffic.foldl (fun q i => (edge q i).1) s

private theorem projectFst (p : Prop) [Decidable p] (x y : α × β) :
    (if p then x else y).1 = if p then x.1 else y.1 := by split <;> rfl

private theorem projectSnd (p : Prop) [Decidable p] (x y : α × β) :
    (if p then x else y).2 = if p then x.2 else y.2 := by split <;> rfl

private theorem decoder_keeps_open (op d same a sa b sb x y)
    (hd : d = 1 ∨ d = 2) (noClose : ¬(d = 1 ∧ (op = 3 ∨ op = 4))) :
    let out := eval op d same a sa b sb x y
    (out.2.1 = 1 ∨ out.2.1 = 2) ∧ (d = 1 → out.1 ≠ 2) := by
  simp only [eval, decision, projectFst, projectSnd]
  bv_checked

private theorem survives_edge (s : State) (i : Inputs) (opened : depthOpen s)
    (hr : i.rst = 0) (keep : ¬ outerClose step s i) :
    (step s i).1.base_q = s.base_q ∧ depthOpen (step s i).1 := by
  by_cases take : (responseQueue s i).1 = 1
  · obtain ⟨valid, ready⟩ := (queue_handshake i.rst s.count_q s.head_q s.tail_q
      i.cmd_valid i.rsp_ready (command s i).2.2).1 take
    have noClose : ¬(s.depth_q = 1 ∧ (i.op = 3 ∨ i.op = 4)) :=
      fun h => keep ⟨h.1, h.2, valid, ready⟩
    have hk := decoder_keeps_open i.op s.depth_q (BitVec.ofBool (i.addr_a == i.addr_b))
      (operandA s i).1 (operandA s i).2 (operandB s i).1 (operandB s i).2
      i.expect_a i.expect_b opened noClose
    change ((command s i).2.1 = 1 ∨ (command s i).2.1 = 2) ∧
      (s.depth_q = 1 → (command s i).1 ≠ 2) at hk
    have noCommit : ¬(s.depth_q = 1 ∧ acceptedAction s i = 2) := by
      intro ⟨outer, commit⟩
      exact hk.2 outer (by simpa only [acceptedAction, take, ite_true] using commit)
    exact ⟨live_isolated s i hr opened noCommit, by simpa [step, depthOpen, hr, take] using hk.1⟩
  · have nop : acceptedAction s i = 0 := by simp only [acceptedAction, ite_eq_right take]
    have preserved : (step s i).1.depth_q = s.depth_q := by
      simp only [step, hr, show (0 : BitVec 1) ≠ 1 by decide, ite_false, ite_eq_right take]
    exact ⟨(hold_images s i hr nop).1, by simpa only [depthOpen, preserved] using opened⟩

private theorem live_after_epoch (s : State) (traffic : List Inputs) (opened : depthOpen s)
    (kept : epochInputs step s traffic) :
    (afterInputs step s traffic).base_q = s.base_q ∧ depthOpen (afterInputs step s traffic) := by
  induction traffic generalizing s with
  | nil => exact ⟨rfl, opened⟩
  | cons i rest ih =>
    obtain ⟨hr, noClose, suffix⟩ := kept
    obtain ⟨unchanged, isOpen⟩ := survives_edge s i opened hr noClose
    obtain ⟨unchangedRest, stillOpen⟩ := ih _ isOpen suffix
    exact ⟨unchangedRest.trans unchanged, stillOpen⟩

private theorem epoch_prefix (s : State) (t : List Inputs) (n : Nat)
    (h : epochInputs step s t) : epochInputs step s (t.take n) := by
  induction n generalizing s t with
  | zero => trivial
  | succ n ih =>
    cases t with
    | nil => trivial
    | cons i tail => exact ⟨h.1, h.2.1, ih _ _ h.2.2⟩

/-- At *every* prefix the extracted RTL retains the initial raw published table and an open depth. -/
theorem rtl_open_epoch_isolation (s : State) (t : List Inputs) (opened : depthOpen s)
    (kept : epochInputs Net.calibration_vault s t) (n : Nat) :
    let state := afterInputs Net.calibration_vault s (t.take n)
    state.base_q = s.base_q ∧ depthOpen state := by
  have eq : Net.calibration_vault = step := funext fun q => funext (edge_refines q)
  rw [eq] at kept ⊢
  exact live_after_epoch s (t.take n) opened (epoch_prefix s t n kept)

/-- An outer abort after the epoch restores the original, physical live image as the working view. -/
theorem rtl_abort_after_epoch (s : State) (t : List Inputs) (i : Inputs)
    (opened : depthOpen s) (kept : epochInputs Net.calibration_vault s t)
    (outer : (afterInputs Net.calibration_vault s t).depth_q = 1)
    (hr : i.rst = 0) (halt : i.op = 4) (valid : i.cmd_valid = 1)
    (ready : (Net.calibration_vault (afterInputs Net.calibration_vault s t) i).2.cmd_ready = 1) :
    let final := (Net.calibration_vault (afterInputs Net.calibration_vault s t) i).1
    final.depth_q = 0 ∧ working final = s.base_q := by
  have eq : Net.calibration_vault = step := funext fun q => funext (edge_refines q)
  rw [eq] at kept outer ready ⊢
  let q := afterInputs step s t
  have take : (responseQueue q i).1 = 1 :=
    (queue_handshake _ _ _ _ _ _ _).2 ⟨valid, ready⟩
  have cmd : command q i = decision 3 0 0 := by
    change q.depth_q = 1 at outer
    simp [command, eval, halt, outer]
  have act : acceptedAction q i = 3 := by simp [acceptedAction, take, cmd, decision]
  have hbase := live_isolated q i hr (Or.inl outer) (by simp [act])
  have d0 : (step q i).1.depth_q = 0 := by simp [step, hr, take, cmd, decision]
  refine ⟨d0, ?_⟩
  change working (step q i).1 = s.base_q
  simpa [working, d0] using hbase.trans (live_after_epoch s t opened kept).1

end Vault
