import Vault.Spec

namespace Vault

/-- The command's state-dependent reply enters the log exactly on its input handshake. -/
def commandArrivals (s : State) (i : Inputs) (pins : Pins) : List Reply :=
  if i.cmd_valid = 1 ∧ pins.cmd_ready = 1 then [(command s i).2.2] else []

def responseDepartures (i : Inputs) (pins : Pins) : List Reply :=
  if pins.rsp_valid = 1 ∧ i.rsp_ready = 1 then [pins.rsp_data] else []

def pendingResponses (s : State) : List Reply := contents s.count_q s.head_q s.tail_q

theorem queue_handshake (rst c h t v r x) :
    (queue rst c h t v r x).1 = 1 ↔ v = 1 ∧ (queue rst c h t v r x).2.2.2.2.2.2 = 1 := by
  have bits : ∀ b : BitVec 1, b = 0 ∨ b = 1 := by decide
  have counts := (by decide : ∀ n : BitVec 2, n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3) c
  rcases bits rst with hz | hz <;> subst rst <;>
    rcases counts with hc | hc | hc | hc <;> subst c <;>
    rcases bits v with hv | hv <;> subst v <;>
    rcases bits r with hr | hr <;> subst r <;> exact of_decide_eq_true rfl

theorem response_conservation_edge (s : State) (i : Inputs) (active : i.rst = 0) (legal : s.count_q ≠ 3) :
    let (next, pins) := step s i
    next.count_q ≠ 3 ∧
      responseDepartures i pins ++ pendingResponses next =
        pendingResponses s ++ commandArrivals s i pins := by
  let qi : QueueInput := ⟨i.cmd_valid, i.rsp_ready, (command s i).2.2⟩
  have balance := queue_conservation s.count_q s.head_q s.tail_q qi legal
  have atPins : (responseQueue s i).1 = 1 ↔ i.cmd_valid = 1 ∧ (responseQueue s i).2.2.2.2.2.2 = 1 :=
    queue_handshake i.rst s.count_q s.head_q s.tail_q i.cmd_valid i.rsp_ready (command s i).2.2
  have old : queue 0 s.count_q s.head_q s.tail_q qi.valid qi.ready qi.reply = responseQueue s i := by
    simp only [responseQueue, active, qi]
  dsimp only at balance
  rw [old] at balance
  simpa only [step, pendingResponses, commandArrivals, responseDepartures,
    arrivals, departures, nextContents, qi, atPins] using balance

/-- Report delivered replies, final buffered replies and accepted-command replies. -/
def responseTrace (edge : State → Inputs → State × Pins) (s : State) :
    List Inputs → List Reply × List Reply × List Reply
  | [] => ([], pendingResponses s, [])
  | i :: rest =>
    let (next, pins) := edge s i
    let logs := responseTrace edge next rest
    (responseDepartures i pins ++ logs.1, logs.2.1, commandArrivals s i pins ++ logs.2.2)

/-- Arbitrarily long histories retain FIFO order as memory, commands and backpressure vary. -/
theorem ordered_responses (s : State) (traffic : List Inputs) (legal : s.count_q ≠ 3)
    (active : ∀ i ∈ traffic, i.rst = 0) :
    let logs := responseTrace step s traffic
    logs.1 ++ logs.2.1 = pendingResponses s ++ logs.2.2 := by
  induction traffic generalizing s with
  | nil => simp [responseTrace]
  | cons i rest ih =>
    have h := response_conservation_edge s i (active i (by simp)) legal
    obtain ⟨valid, edgeBalance⟩ := h
    change responseDepartures i (step s i).2 ++ pendingResponses (step s i).1 =
      pendingResponses s ++ commandArrivals s i (step s i).2 at edgeBalance
    have hr : ∀ j ∈ rest, j.rst = 0 := fun j hj => active j (List.mem_cons_of_mem _ hj)
    let logs := responseTrace step (step s i).1 rest
    have tailBalance : logs.1 ++ logs.2.1 = pendingResponses (step s i).1 ++ logs.2.2 := ih _ valid hr
    change (responseDepartures i (step s i).2 ++ logs.1) ++ logs.2.1 =
      pendingResponses s ++ (commandArrivals s i (step s i).2 ++ logs.2.2)
    rw [List.append_assoc, tailBalance, ← List.append_assoc, edgeBalance, List.append_assoc]

end Vault
