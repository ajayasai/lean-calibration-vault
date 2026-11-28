namespace Vault

abbrev Word := BitVec 13
abbrev Plane := BitVec 208
abbrev Reply := BitVec 11

structure State where
  base_q : Plane
  outer_q : Plane
  inner_q : Plane
  depth_q : BitVec 2
  count_q : BitVec 2
  head_q : Reply
  tail_q : Reply
  deriving DecidableEq, Repr

structure Inputs where
  rst : BitVec 1
  cmd_valid : BitVec 1
  rsp_ready : BitVec 1
  op : BitVec 3
  addr_a : BitVec 4
  addr_b : BitVec 4
  expect_a : BitVec 8
  expect_b : BitVec 8
  value_a : BitVec 8
  value_b : BitVec 8
  flip_mask : Word
  deriving DecidableEq, Repr

structure Pins where
  cmd_ready : BitVec 1
  rsp_valid : BitVec 1
  rsp_data : Reply
  deriving DecidableEq, Repr

def initial : State := ⟨0, 0, 0, 0, 0, 0, 0⟩

end Vault
