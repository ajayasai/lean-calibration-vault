import Std.Tactic.BVDecide

namespace Vault

namespace Hamming

def foldBits (n : Nat) (x : BitVec 13) : BitVec 13 := x ^^^ (x >>> n)

/-- XOR-fold the thirteen bits into bit zero. The padded high bits are zero. -/
def parity (x : BitVec 13) : BitVec 1 :=
  (foldBits 1 (foldBits 2 (foldBits 4 (foldBits 8 x)))).extractLsb' 0 1

/-- Column j of the Hamming check matrix is j for positions 1 through 12. -/
def syndrome (x : BitVec 13) : BitVec 4 :=
  parity (x &&& 0xf80) ++ parity (x &&& 0x878) ++
  parity (x &&& 0x666) ++ parity (x &&& 0x555)

/-- Place eight payload bits and four check bits into Hamming positions 1 through 12. -/
def place (d : BitVec 8) (p : BitVec 4) : BitVec 12 :=
  d.extractLsb' 4 4 ++ p.extractLsb' 3 1 ++ d.extractLsb' 1 3 ++
  p.extractLsb' 2 1 ++ d.extractLsb' 0 1 ++ p.extractLsb' 0 2

def payload (x : BitVec 13) : BitVec 8 :=
  x.extractLsb' 8 4 ++ x.extractLsb' 4 3 ++ x.extractLsb' 2 1

/-- A bit position is zero-based on the external 13-bit wire. -/
def bitMask (j : BitVec 4) : BitVec 13 := 1#13 <<< j

end Hamming

open Hamming

/-- Solve each parity equation on a word whose four check bits start at zero. -/
def encode (data : BitVec 8) : BitVec 13 :=
  let check := syndrome (0#1 ++ place data 0)
  let word := place data check
  parity (0#1 ++ word) ++ word

/-- Return the payload and one of clean=0, corrected=1 or uncorrectable=2. -/
def decode (word : BitVec 13) : BitVec 8 × BitVec 2 :=
  let s := syndrome word
  if parity word = 0 then
    if s = 0 then (payload word, 0) else (0, 2)
  else if s ≤ 12 then
    -- For s=0 the error was in overall parity. Shift 15 produces an empty data flip.
    (payload (word ^^^ bitMask (s - 1)), 1)
  else (0, 2)

end Vault
