import Vault.Extracted
import Vault.CodecProofs

namespace Vault

set_option maxHeartbeats 16000000
set_option maxRecDepth 65536

/-- All 256 bytes agree with the generator matrix on the actual encoder output pins. -/
theorem encode_refines (d : BitVec 8) : Net.cal_encode d = encode d := by
  decide +revert

/-- Check every received word, including arbitrary corruptions beyond the SECDED guarantee. -/
theorem decode_refines (w : BitVec 13) : Net.cal_decode w = decode w := by
  decide +revert

theorem rtl_clean (d : BitVec 8) : Net.cal_decode (Net.cal_encode d) = (d, 0) := by
  rw [encode_refines, decode_refines, clean_roundtrip]

theorem rtl_single (d : BitVec 8) (j : BitVec 4) (h : j < 13) :
    Net.cal_decode (Net.cal_encode d ^^^ Hamming.bitMask j) = (d, 1) := by
  rw [encode_refines, decode_refines, single_bit_corrected d j h]

theorem rtl_double (d : BitVec 8) (j k : BitVec 4) (hj : j < 13) (hk : k < 13) (hne : j ≠ k) :
    Net.cal_decode (Net.cal_encode d ^^^ Hamming.bitMask j ^^^ Hamming.bitMask k) = (0, 2) := by
  rw [encode_refines, decode_refines, double_bit_detected d j k hj hk hne]

end Vault
