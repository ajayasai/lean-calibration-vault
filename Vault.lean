import Vault.Atomic
import Vault.IsolationTrace
import Vault.Refinement
import Vault.ResponseTrace
import Vault.Transactions

namespace Vault

/-- In a reset-free interval the physical pins and the two RTL response registers
    account for the ordered replies of all accepted state-dependent commands. -/
theorem rtl_ordered_responses (s : State) (traffic : List Inputs) (legal : s.count_q ≠ 3)
    (active : ∀ i ∈ traffic, i.rst = 0) :
    let logs := responseTrace Net.calibration_vault s traffic
    logs.1 ++ logs.2.1 = pendingResponses s ++ logs.2.2 := by
  have eq : Net.calibration_vault = step := funext fun state => funext (edge_refines state)
  rw [eq]
  exact ordered_responses s traffic legal active

theorem rtl_reset (s : State) (i : Inputs) (reset : i.rst = 1) :
    Net.calibration_vault s i = (initial, ⟨0, 0, 0⟩) := by
  rw [edge_refines, reset_edge s i reset]

/-- Every live row is published together on an accepted outer commit. -/
theorem rtl_publishes (s : State) (i : Inputs) (active : i.rst = 0) (depth : s.depth_q = 1)
    (commit : i.op = 3) (valid : i.cmd_valid = 1)
    (ready : (Net.calibration_vault s i).2.cmd_ready = 1) :
    (Net.calibration_vault s i).1.base_q = s.outer_q := by
  rw [edge_refines] at ready ⊢
  have take : (responseQueue s i).1 = 1 :=
    (queue_handshake _ _ _ _ _ _ _).2 ⟨valid, ready⟩
  exact (publish_table s i active depth commit take).1

end Vault
