import Vault.Wiring
import Vault.CodecRefinement
import Vault.ControlRefinement
import Vault.StorageRefinement

namespace Vault

/-- Compose five universally verified leaf functions with the checked top-level wiring. -/
theorem edge_refines (s : State) (i : Inputs) : Net.calibration_vault s i = step s i := by
  have enc : Net.cal_encode = encode := funext encode_refines
  have dec : Net.cal_decode = decode := funext decode_refines
  have ev : Net.cal_eval = eval := by funext; apply eval_refines
  have fifo : Net.cal_queue = queue := by funext; apply queue_refines
  have storage : Net.cal_row = row := by funext; apply row_refines
  simpa only [Net.calibration_vault, enc, dec, ev, fifo, storage] using wiring_refines s i

/-- Every item contains the entire post-edge register state and the pre-edge output pins. -/
def observe (edge : State → Inputs → State × Pins) (s : State) : List Inputs → List (State × Pins)
  | [] => []
  | i :: tail =>
    let result := edge s i
    result :: observe edge result.1 tail

theorem trace_refines (s : State) (inputs : List Inputs) :
    observe Net.calibration_vault s inputs = observe step s inputs := by
  have eq : Net.calibration_vault = step := funext fun state => funext (edge_refines state)
  exact congrArg (fun edge => observe edge s inputs) eq

end Vault
