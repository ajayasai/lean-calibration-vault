import Std

namespace Vault

abbrev RowWords := BitVec 13 × BitVec 13 × BitVec 13

/-- Physical codeword seen by a working-view read, including its ECC bits. -/
def rowVisible (base outer inner : BitVec 13) (depth : BitVec 2) : BitVec 13 :=
  if depth = 1 then outer else if depth = 2 then inner else base

/-- Copy, merge, and discard are defined on a triple of entire codewords. -/
def row (base outer inner : BitVec 13) (depth : BitVec 2) (act : BitVec 3)
    (hit_a hit_b : BitVec 1) (new_a new_b flip_mask repair : BitVec 13) : RowWords :=
  let unchanged := (base, outer, inner)
  if act = 1 then
    if depth = 0 then (base, base, inner)
    else if depth = 1 then (base, outer, outer) else unchanged
  else if act = 2 then
    if depth = 1 then (outer, 0, inner)
    else if depth = 2 then (base, inner, 0) else unchanged
  else if act = 3 then
    if depth = 1 then (base, 0, inner)
    else if depth = 2 then (base, outer, 0) else unchanged
  else
    let old := rowVisible base outer inner depth
    let word :=
      if act = 4 then
        if hit_a = 1 then new_a else if hit_b = 1 then new_b else old
      else if act = 5 ∧ hit_a = 1 then old ^^^ flip_mask
      else if act = 6 ∧ hit_a = 1 then repair
      else old
    if depth = 0 then (word, outer, inner)
    else if depth = 1 then (base, word, inner)
    else if depth = 2 then (base, outer, word) else unchanged

theorem row_hold (b o i : BitVec 13) (d : BitVec 2) (ha hb : BitVec 1)
    (a v f r : BitVec 13) : row b o i d 0 ha hb a v f r = (b, o, i) := by
  by_cases z : d = 0 <;> by_cases x : d = 1 <;> by_cases y : d = 2 <;>
    simp_all [row, rowVisible]

theorem row_invalid_depth (b o i : BitVec 13) (action : BitVec 3)
    (ha hb : BitVec 1) (a v f r : BitVec 13) :
    row b o i 3 action ha hb a v f r = (b, o, i) := by
  by_cases p : action = 1 <;> by_cases c : action = 2 <;> by_cases q : action = 3 <;>
    simp_all [row]

/-- A new savepoint contains a bit-identical snapshot, including any latent fault. -/
theorem row_push_copies (b o i : BitVec 13) :
    row b o i 0 1 0 0 0 0 0 0 = (b, b, i) ∧
    row b o i 1 1 0 0 0 0 0 0 = (b, o, o) := by simp [row]

/-- Nonmatching rows survive any CAS, fault injection or scrub in any plane. -/
theorem row_miss (b o i : BitVec 13) (d : BitVec 2) (action : BitVec 3)
    (h : action = 4 ∨ action = 5 ∨ action = 6) (a v f r : BitVec 13) :
    row b o i d action 0 0 a v f r = (b, o, i) := by
  rcases h with h | h | h <;> subst action <;>
    by_cases z : d = 0 <;> by_cases x : d = 1 <;> by_cases y : d = 2 <;>
    simp_all [row, rowVisible]

/-- A and B can target different rows of the same active plane on one CAS edge. -/
theorem row_pair_placements (b o i a v : BitVec 13) :
    row b o i 0 4 1 0 a v 0 0 = (a, o, i) ∧
    row b o i 0 4 0 1 a v 0 0 = (v, o, i) ∧
    row b o i 1 4 1 0 a v 0 0 = (b, a, i) ∧
    row b o i 1 4 0 1 a v 0 0 = (b, v, i) ∧
    row b o i 2 4 1 0 a v 0 0 = (b, o, a) ∧
    row b o i 2 4 0 1 a v 0 0 = (b, o, v) := by simp [row]

/-- Raw fault injection and canonical repair affect just the selected version. -/
theorem row_maintenance_placements (b o i f r : BitVec 13) :
    row b o i 0 5 1 0 0 0 f r = (b ^^^ f, o, i) ∧
    row b o i 1 5 1 0 0 0 f r = (b, o ^^^ f, i) ∧
    row b o i 2 5 1 0 0 0 f r = (b, o, i ^^^ f) ∧
    row b o i 0 6 1 0 0 0 f r = (r, o, i) ∧
    row b o i 1 6 1 0 0 0 f r = (b, r, i) ∧
    row b o i 2 6 1 0 0 0 f r = (b, o, r) := by simp [row, rowVisible]

/-- Arbitrary accepted data-edit histories at a fixed nesting depth. -/
inductive RowEditKind where
  | pairWrite | flip | scrub

structure RowEdit where
  kind : RowEditKind
  hitA : BitVec 1
  hitB : BitVec 1
  wordA : BitVec 13
  wordB : BitVec 13
  fault : BitVec 13
  repair : BitVec 13

def RowEdit.apply (e : RowEdit) (d : BitVec 2) (s : RowWords) : RowWords :=
  let act : BitVec 3 := match e.kind with
    | .pairWrite => 4 | .flip => 5 | .scrub => 6
  row s.1 s.2.1 s.2.2 d act e.hitA e.hitB e.wordA e.wordB e.fault e.repair

def rowEdits (depth : BitVec 2) (s : RowWords) (edits : List RowEdit) : RowWords :=
  edits.foldl (fun state e => e.apply depth state) s

/-- At depth two, the complete history of data edits is invisible to both ancestors. -/
theorem row_inner_isolation (s : RowWords) (edits : List RowEdit) :
    (rowEdits 2 s edits).1 = s.1 ∧ (rowEdits 2 s edits).2.1 = s.2.1 := by
  induction edits generalizing s with
  | nil => exact ⟨rfl, rfl⟩
  | cons e rest ih =>
    obtain ⟨hb, ho⟩ := ih (e.apply 2 s)
    change (rowEdits 2 (e.apply 2 s) rest).1 = s.1 ∧
      (rowEdits 2 (e.apply 2 s) rest).2.1 = s.2.1
    rw [hb, ho]
    cases h : e.kind <;> simp [RowEdit.apply, row, h]

/-- Arbitrarily many outer edits preserve the live image. -/
theorem row_outer_isolation (s : RowWords) (edits : List RowEdit) :
    (rowEdits 1 s edits).1 = s.1 := by
  induction edits generalizing s with
  | nil => rfl
  | cons e rest ih =>
    change (rowEdits 1 (e.apply 1 s) rest).1 = s.1
    rw [ih]
    cases h : e.kind <;> simp [RowEdit.apply, row, h]

/-- Nested abort restores the parent after any finite stream of child CAS/FLIP/SCRUB operations. -/
theorem row_inner_abort_restores (b o stale : BitVec 13) (edits : List RowEdit) :
    let pushed := row b o stale 1 1 0 0 0 0 0 0
    let q := rowEdits 2 pushed edits
    row q.1 q.2.1 q.2.2 2 3 0 0 0 0 0 0 = (b, o, 0) := by
  have ⟨hb, ho⟩ := row_inner_isolation (b, o, o) edits
  simpa [row] using And.intro hb ho

/-- Nested commit publishes only to the outer version. A subsequent outer abort
    restores the original live word even when the child's committed word was faulty. -/
theorem row_closed_nested_commit (b o child : BitVec 13) :
    let merged := row b o child 2 2 0 0 0 0 0 0
    merged = (b, child, 0) ∧
    row merged.1 merged.2.1 merged.2.2 1 3 0 0 0 0 0 0 = (b, 0, 0) ∧
    row merged.1 merged.2.1 merged.2.2 1 2 0 0 0 0 0 0 = (child, 0, 0) := by
  simp [row]

end Vault
