import Std.Tactic.BVDecide

namespace Vault

abbrev EvalResult := BitVec 3 × BitVec 2 × BitVec 11
abbrev QueueResult :=
  BitVec 1 × BitVec 1 × BitVec 11 × BitVec 2 × BitVec 11 × BitVec 11 × BitVec 1

/-- An action and the new transaction depth accompany each status/data response. -/
def decision (act : BitVec 3) (depth : BitVec 2) (status : BitVec 3)
    (data : BitVec 8 := 0) : EvalResult := (act, depth, status ++ data)

def eval (op : BitVec 3) (depth : BitVec 2) (aliasAddr : BitVec 1)
    (aData : BitVec 8) (aStat : BitVec 2) (bData : BitVec 8) (bStat : BitVec 2)
    (expectA expectB : BitVec 8) : EvalResult :=
  if depth = 3 then decision 0 depth 4
  else if op = 0 ∨ op = 1 then
    if aStat = 0 then decision 0 depth 0 aData
    else if aStat = 1 then decision 0 depth 1 aData
    else decision 0 depth 2
  else if op = 2 then
    if depth = 2 then decision 0 depth 4 else decision 1 (depth + 1) 0
  else if op = 3 ∨ op = 4 then
    if depth = 0 then decision 0 depth 4
    else decision (if op = 3 then 2 else 3) (depth - 1) 0
  else if op = 5 then
    if aliasAddr ≠ 0 then decision 0 depth 5
    else if aStat ≥ 2 ∨ bStat ≥ 2 then decision 0 depth 2
    else if aData ≠ expectA ∨ bData ≠ expectB then decision 0 depth 3
    else decision 4 depth (if aStat = 1 ∨ bStat = 1 then 1 else 0)
  else if op = 6 then decision 5 depth 0
  else if aStat = 0 then decision 0 depth 0 aData
  else if aStat = 1 then decision 6 depth 1 aData
  else decision 0 depth 2

/-- The public interpretation of the registered FIFO fields. -/
def contents (count : BitVec 2) (head tail : BitVec 11) : List (BitVec 11) :=
  if count = 1 then [head] else if count = 2 then [head, tail] else []

/-- The mathematical FIFO pops the old oldest item first, then appends to the list. -/
def queue (rst : BitVec 1) (count : BitVec 2) (head tail : BitVec 11)
    (valid ready : BitVec 1) (reply : BitVec 11) : QueueResult :=
  if rst ≠ 0 ∨ count = 3 then (0, 0, 0, 0, 0, 0, 0) else
    let old := contents count head tail
    let remaining := if ready = 1 then old.drop 1 else old
    let room := remaining.length < 2
    let append := valid = 1 ∧ room
    let next := if append then remaining ++ [reply] else remaining
    (BitVec.ofBool (decide append), BitVec.ofBool (!old.isEmpty), old[0]?.getD 0,
     BitVec.ofNat 2 next.length, next[0]?.getD 0, next[1]?.getD 0, BitVec.ofBool (decide room))

/-- A bad active depth cannot change storage or disclose decoded data. -/
theorem invalid_depth (op aliasAddr aData aStat bData bStat x y) :
    eval op 3 aliasAddr aData aStat bData bStat x y = decision 0 3 4 := by simp [eval]

/-- Target identity takes precedence over integrity or data comparisons. -/
theorem cas_alias (d a sa b sb x y) (ok : d ≠ 3) :
    eval 5 d 1 a sa b sb x y = decision 0 d 5 := by simp_all [eval]

theorem cas_integrity_failure (d a sa b sb x y) (ok : d ≠ 3) (bad : sa ≥ 2 ∨ sb ≥ 2) :
    eval 5 d 0 a sa b sb x y = decision 0 d 2 := by simp_all [eval]

theorem cas_compare_failure (d a sa b sb x y) (ok : d ≠ 3) (ecc : ¬(sa ≥ 2 ∨ sb ≥ 2))
    (mismatch : a ≠ x ∨ b ≠ y) :
    eval 5 d 0 a sa b sb x y = decision 0 d 3 := by
  have h1 : ¬d = 3#2 := ok
  have h2 : ¬(2#2 ≤ sa ∨ 2#2 ≤ sb) := ecc
  simp [eval, *]

theorem cas_pair_success (d a sa b sb) (ok : d ≠ 3) (ecc : ¬(sa ≥ 2 ∨ sb ≥ 2)) :
    eval 5 d 0 a sa b sb a b = decision 4 d (if sa = 1 ∨ sb = 1 then 1 else 0) := by
  have h1 : ¬d = 3#2 := ok
  have h2 : ¬(2#2 ≤ sa ∨ 2#2 ≤ sb) := ecc
  simp [eval, *]

theorem reset_queue (c h t v r data) : queue 1 c h t v r data = (0, 0, 0, 0, 0, 0, 0) := by
  simp [queue]

theorem invalid_queue_recovers (rst h t v r data) : queue rst 3 h t v r data = (0, 0, 0, 0, 0, 0, 0) := by
  simp [queue]

/-- With a full, stalled queue neither the visible head nor the pending tail can change. -/
theorem full_backpressure (h t v data) : queue 0 2 h t v 0 data = (0, 1, h, 2, h, t, 0) := by
  simp [queue, contents, BitVec.ofBool]

/-- A simultaneous dequeue/enqueue on a full queue preserves the previous tail as the new head. -/
theorem full_exchange (h t data) : queue 0 2 h t 1 1 data = (1, 1, h, 2, t, data, 1) := by
  rfl

theorem empty_accept (h t r data) : queue 0 0 h t 1 r data = (1, 0, 0, 1, data, 0, 1) := by
  have choices := (by decide : ∀ x : BitVec 1, x = 0 ∨ x = 1) r
  rcases choices with hr | hr <;> subst r <;> rfl

/-- A stimulus during a reset-free interval. -/
structure QueueInput where
  valid : BitVec 1
  ready : BitVec 1
  reply : BitVec 11

def departures (q : QueueResult) (i : QueueInput) : List (BitVec 11) :=
  if q.2.1 = 1 ∧ i.ready = 1 then [q.2.2.1] else []

def arrivals (q : QueueResult) (i : QueueInput) : List (BitVec 11) :=
  if q.1 = 1 then [i.reply] else []

def nextContents (q : QueueResult) : List (BitVec 11) :=
  contents q.2.2.2.1 q.2.2.2.2.1 q.2.2.2.2.2.1

/-- Conservation on one legal edge includes both simultaneous handshakes. -/
theorem queue_conservation (count : BitVec 2) (head tail : BitVec 11) (i : QueueInput)
    (legal : count ≠ 3) :
    let q := queue 0 count head tail i.valid i.ready i.reply
    q.2.2.2.1 ≠ 3 ∧ departures q i ++ nextContents q = contents count head tail ++ arrivals q i := by
  obtain ⟨v, r, x⟩ := i
  have values := (by decide : ∀ c : BitVec 2, c = 0 ∨ c = 1 ∨ c = 2 ∨ c = 3) count
  have control : ∀ b : BitVec 1, b = 0 ∨ b = 1 := by decide
  rcases values with hc | hc | hc | hc <;> subst count <;> try contradiction
  all_goals
    rcases control v with hv | hv <;> subst v <;>
      rcases control r with hr | hr <;> subst r <;> exact ⟨of_decide_eq_true rfl, rfl⟩

/-- Return the delivered stream, final pending items, and accepted stream. -/
def queueTrace (count : BitVec 2) (head tail : BitVec 11) :
    List QueueInput → List (BitVec 11) × List (BitVec 11) × List (BitVec 11)
  | [] => ([], contents count head tail, [])
  | i :: rest =>
    let q := queue 0 count head tail i.valid i.ready i.reply
    let logs := queueTrace q.2.2.2.1 q.2.2.2.2.1 q.2.2.2.2.2.1 rest
    (departures q i ++ logs.1, logs.2.1, arrivals q i ++ logs.2.2)

/-- No dropped, reordered or invented replies on any finite reset-free interval. -/
theorem ordered_queue_trace (count : BitVec 2) (head tail : BitVec 11) (traffic : List QueueInput)
    (legal : count ≠ 3) :
    let logs := queueTrace count head tail traffic
    logs.1 ++ logs.2.1 = contents count head tail ++ logs.2.2 := by
  induction traffic generalizing count head tail with
  | nil => simp [queueTrace]
  | cons i rest ih =>
    let q := queue 0 count head tail i.valid i.ready i.reply
    obtain ⟨legal', balance⟩ := queue_conservation count head tail i legal
    let logs := queueTrace q.2.2.2.1 q.2.2.2.2.1 q.2.2.2.2.2.1 rest
    have tailBalance : logs.1 ++ logs.2.1 = nextContents q ++ logs.2.2 :=
      ih _ _ _ legal'
    change (departures q i ++ logs.1) ++ logs.2.1 = contents count head tail ++ (arrivals q i ++ logs.2.2)
    rw [List.append_assoc, tailBalance, ← List.append_assoc, balance, List.append_assoc]

end Vault
