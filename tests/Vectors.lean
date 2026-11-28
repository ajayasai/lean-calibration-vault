import Vault.Spec

open Vault
namespace Vectors

def commandInput (op : BitVec 3) : Inputs :=
  ⟨0, 1, 1, op, 0, 0, 0, 0, 0, 0, 0⟩

def reset : Inputs := { commandInput 0 with rst := 1 }
def idle : Inputs := { commandInput 0 with cmd_valid := 0 }
def access (op : BitVec 3) (addr : BitVec 4) : Inputs :=
  { commandInput op with addr_a := addr }
def inject (addr : BitVec 4) (mask : Word) : Inputs :=
  { access 6 addr with flip_mask := mask }
def comparePair (a b : BitVec 4) (x y newX newY : BitVec 8) : Inputs :=
  { commandInput 5 with
    addr_a := a, addr_b := b, expect_a := x, expect_b := y
    value_a := newX, value_b := newY }

-- Check the complete nesting lifecycle at the extreme addresses. Commands in
-- the full FIFO interval include one held-valid mutation that must not execute.
def directed : List Inputs :=
  [reset, access 0 15, comparePair 0 15 0 0 0x12 0x34,
   commandInput 2, comparePair 0 15 0x12 0x34 0x56 0x78, commandInput 2,
   comparePair 0 15 0x56 0x78 0x9A 0xBC, access 1 15, access 0 15,
   inject 0 1, access 0 0, access 7 0, access 0 0,
   inject 15 3, access 0 15, access 7 15, comparePair 15 15 0 0 1 2,
   comparePair 0 15 0x9A 0xBC 1 2, commandInput 4, access 0 15, access 1 15,
   commandInput 2, comparePair 0 15 0x56 0x78 0xDE 0xAD,
   commandInput 3, access 1 15, access 0 15, commandInput 3, access 1 0,
   commandInput 4, comparePair 0 15 0x55 0x66 1 2,
   commandInput 2, commandInput 2, commandInput 2, commandInput 4, commandInput 4,
   idle, idle, {access 0 0 with rsp_ready := 0}, {access 1 15 with rsp_ready := 0},
   {inject 0 1 with rsp_ready := 0}, {inject 15 3 with rsp_ready := 0},
   access 0 0, commandInput 2, reset, idle]

def nextRandom : StateM UInt32 Nat := do
  let x ← get
  let x := x ^^^ (x <<< 13)
  let x := x ^^^ (x >>> 17)
  let x := x ^^^ (x <<< 5)
  set x
  return x.toNat

def randomInput (s : State) (cycle : Nat) : StateM UInt32 Inputs := do
  let flags ← nextRandom
  let addrs ← nextRandom
  let vals ← nextRandom
  let faults ← nextRandom
  let a := BitVec.ofNat 4 addrs
  let b := BitVec.ofNat 4 (addrs / 16)
  let actualA := (decode (readAt (working s) a)).1
  let actualB := (decode (readAt (working s) b)).1
  let bitA : Word := 1 <<< (faults % 13)
  let bitB : Word := 1 <<< ((faults / 16) % 13)
  return {
    rst := BitVec.ofBool (cycle % 751 == 750)
    cmd_valid := BitVec.ofBool (flags % 8 != 0)
    rsp_ready := BitVec.ofBool ((flags / 8) % 4 != 0)
    op := BitVec.ofNat 3 (flags / 32)
    addr_a := a, addr_b := b
    expect_a := if flags.testBit 10 then actualA else BitVec.ofNat 8 (vals / 65536)
    expect_b := if flags.testBit 10 then actualB else BitVec.ofNat 8 (vals / 16777216)
    value_a := BitVec.ofNat 8 vals, value_b := BitVec.ofNat 8 (vals / 256)
    flip_mask := if faults.testBit 10 then bitA else bitA ||| bitB }

def hex (x : BitVec n) := String.ofList (Nat.toDigits 16 x.toNat)

def writeCycle (s : State) (i : Inputs) : IO State := do
  let (n, pins) := step s i
  let stimulus := i.rst ++ i.cmd_valid ++ i.rsp_ready ++ i.op ++ i.addr_a ++ i.addr_b ++
    i.expect_a ++ i.expect_b ++ i.value_a ++ i.value_b ++ i.flip_mask
  let outputs := pins.cmd_ready ++ pins.rsp_valid ++ pins.rsp_data
  let stored := n.base_q ++ n.outer_q ++ n.inner_q ++ n.depth_q ++ n.count_q ++ n.head_q ++ n.tail_q
  IO.println s!"{hex stimulus} {hex outputs} {hex stored}"
  return n

end Vectors

def main : IO Unit := do
  let mut s := initial
  for i in Vectors.directed do
    s ← Vectors.writeCycle s i
  -- Exercise every physical one-bit and two-bit mask through real transactions.
  for j in [:13] do
    let a := BitVec.ofNat 4 j
    let f : Word := 1 <<< j
    for i in [Vectors.inject a f, Vectors.access 0 a, Vectors.access 7 a, Vectors.access 0 a] do
      s ← Vectors.writeCycle s i
    for k in [j+1:13] do
      let pair := f ||| (1 <<< k)
      for i in [Vectors.inject a pair, Vectors.access 0 a, Vectors.access 7 a,
                Vectors.inject a pair, Vectors.access 0 a] do
        s ← Vectors.writeCycle s i
  let mut seed : UInt32 := 0xA17C936D
  for cycle in [:4096] do
    let (i, nextSeed) := (Vectors.randomInput s cycle).run seed
    seed := nextSeed
    s ← Vectors.writeCycle s i
