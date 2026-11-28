import Vault.Checked
import Vault.Extracted
import Vault.Control

namespace Vault

set_option maxRecDepth 16384
set_option maxHeartbeats 8000000

private theorem first_if (p : Prop) [Decidable p] (x y : α × β) :
    (if p then x else y).1 = if p then x.1 else y.1 := by split <;> rfl

private theorem second_if (p : Prop) [Decidable p] (x y : α × β) :
    (if p then x else y).2 = if p then x.2 else y.2 := by split <;> rfl

/-- Every output bit of the elaborated command decoder agrees on all binary inputs. -/
theorem eval_refines (op depth aliasAddr aData aStat bData bStat expectA expectB) :
    Net.cal_eval op depth aliasAddr aData aStat bData bStat expectA expectB =
    eval op depth aliasAddr aData aStat bData bStat expectA expectB := by
  apply Prod.ext
  · simp only [Net.cal_eval, eval, decision, first_if]
    bv_checked
  · apply Prod.ext
    all_goals
      simp only [Net.cal_eval, eval, decision, first_if, second_if]
      bv_checked

/-- All data words remain symbolic while the finite handshake cases reduce in the kernel. -/
theorem queue_refines (rst count head tail valid ready reply) :
    Net.cal_queue rst count head tail valid ready reply = queue rst count head tail valid ready reply := by
  have bitCases : ∀ b : BitVec 1, b = 0 ∨ b = 1 := by decide
  have countCases := (by decide : ∀ c : BitVec 2, c = 0 ∨ c = 1 ∨ c = 2 ∨ c = 3) count
  rcases bitCases rst with hr | hr <;> subst rst <;>
    rcases countCases with hc | hc | hc | hc <;> subst count <;>
    rcases bitCases valid with hv | hv <;> subst valid <;>
    rcases bitCases ready with hp | hp <;> subst ready <;> first | rfl | simp [Net.cal_queue, queue, contents, BitVec.ofBool]

end Vault
