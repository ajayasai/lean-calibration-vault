import Vault.Types
import Vault.Codec
import Vault.Storage
import Vault.Control

namespace Vault

/-- A plane consists of sixteen 13-bit words, with address zero at the LSB. -/
def readAt (plane : Plane) (addr : BitVec 4) : Word :=
  plane.extractLsb' (13 * addr.toNat) 13

def packPlane (f : BitVec 4 → Word) : Plane :=
  f 15 ++ f 14 ++ f 13 ++ f 12 ++ f 11 ++ f 10 ++ f 9 ++ f 8 ++
  f 7 ++ f 6 ++ f 5 ++ f 4 ++ f 3 ++ f 2 ++ f 1 ++ f 0

def working (s : State) : Plane :=
  if s.depth_q = 1 then s.outer_q else if s.depth_q = 2 then s.inner_q else s.base_q

def operandA (s : State) (i : Inputs) :=
  decode (readAt (if i.op = 1 then s.base_q else working s) i.addr_a)

def operandB (s : State) (i : Inputs) := decode (readAt (working s) i.addr_b)

def command (s : State) (i : Inputs) : EvalResult :=
  let a := operandA s i
  let b := operandB s i
  eval i.op s.depth_q (BitVec.ofBool (i.addr_a == i.addr_b))
    a.1 a.2 b.1 b.2 i.expect_a i.expect_b

def responseQueue (s : State) (i : Inputs) : QueueResult :=
  queue i.rst s.count_q s.head_q s.tail_q i.cmd_valid i.rsp_ready (command s i).2.2

def acceptedAction (s : State) (i : Inputs) : BitVec 3 :=
  if (responseQueue s i).1 = 1 then (command s i).1 else 0

def updateWord (s : State) (i : Inputs) (j : BitVec 4) : Word × Word × Word :=
  row (readAt s.base_q j) (readAt s.outer_q j) (readAt s.inner_q j)
    s.depth_q (acceptedAction s i) (BitVec.ofBool (i.addr_a == j)) (BitVec.ofBool (i.addr_b == j))
    (encode i.value_a) (encode i.value_b) i.flip_mask (encode (operandA s i).1)

/-- One edge returns all post-edge state and the pins sampled immediately before it. -/
def step (s : State) (i : Inputs) : State × Pins :=
  let q := responseQueue s i
  let rows := updateWord s i
  let next : State := {
    base_q := if i.rst = 1 then 0 else packPlane (fun j => (rows j).1)
    outer_q := if i.rst = 1 then 0 else packPlane (fun j => (rows j).2.1)
    inner_q := if i.rst = 1 then 0 else packPlane (fun j => (rows j).2.2)
    depth_q := if i.rst = 1 then 0 else if q.1 = 1 then (command s i).2.1 else s.depth_q
    count_q := q.2.2.2.1
    head_q := q.2.2.2.2.1
    tail_q := q.2.2.2.2.2.1 }
  (next, ⟨q.2.2.2.2.2.2, q.2.1, q.2.2.1⟩)

end Vault
