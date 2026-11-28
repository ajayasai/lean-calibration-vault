"""Prove three concrete RTL counterexamples and reject their original refinement proofs."""

from dataclasses import dataclass
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

from verify import synthesize


ROOT = Path(__file__).resolve().parents[1]


@dataclass(frozen=True)
class Mutation:
    title: str
    rtl: str
    original: str
    replacement: str
    spec: str
    proof: str
    theorem: str
    witness: str
    observation: str


MUTATIONS = (
    Mutation(
        title="Inner commit publishes early",
        rtl="storage.v",
        original="assign nb = at_outer && commit ? outer",
        replacement="assign nb = at_inner && commit ? inner : at_outer && commit ? outer",
        spec="Storage",
        proof="StorageRefinement",
        theorem="row_refines",
        witness="""
def actual := Net.cal_row 1 2 4 2 2 0 0 0 0 0 0
def expected := row 1 2 4 2 2 0 0 0 0 0 0
example : expected = (1, 4, 0) := by decide
example : actual = (4, 4, 0) := by decide
example : actual ≠ expected := by decide
""",
        observation="At depth 2, committing inner word 4 must preserve live word 1. "
                    "The mutant changes the live word to 4.",
    ),
    Mutation(
        title="Concurrent dequeue and enqueue skip the second reply",
        rtl="control.v",
        original="full && pop ? tail :",
        replacement="full && pop ? (accept ? reply : tail) :",
        spec="Control",
        proof="ControlRefinement",
        theorem="queue_refines",
        witness="""
def actual := Net.cal_queue 0 2 11 22 1 1 33
def expected := queue 0 2 11 22 1 1 33
example : expected = (1, 1, 11, 2, 22, 33, 1) := by decide
example : actual = (1, 1, 11, 2, 33, 33, 1) := by decide
example : actual ≠ expected := by decide
""",
        observation="Popping 11 and appending 33 to [11, 22] must leave [22, 33]. "
                    "The mutant leaves [33, 33].",
    ),
    Mutation(
        title="Live reads expose an uncommitted working row",
        rtl="calibration_vault.v",
        original="pick_row(op == 3'd1 ? base_q : working_plane, addr_a)",
        replacement="pick_row(working_plane, addr_a)",
        spec="Spec",
        proof="Wiring",
        theorem="wiring_refines",
        witness="""
set_option maxRecDepth 32768
def before : State := {initial with base_q := (encode 17).setWidth 208,
  outer_q := (encode 34).setWidth 208, depth_q := 1}
def readLive : Inputs := ⟨0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0⟩
def actual := Net.calibration_vault before readLive
def expected := step before readLive
example : expected.2.cmd_ready = 1 ∧ expected.1.count_q = 1 ∧ expected.1.head_q = 17 := by decide
example : actual.2.cmd_ready = 1 ∧ actual.1.count_q = 1 ∧ actual.1.head_q = 34 := by decide
example : actual.1.head_q ≠ expected.1.head_q := by decide
""",
        observation="An accepted live read at depth 1 must enqueue clean byte 17. "
                    "The mutant enqueues the uncommitted outer byte 34.",
    ),
)


def run(project, *command, check=True):
    result = subprocess.run(command, cwd=project, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            encoding="utf-8", errors="replace")
    if check and result.returncode != 0:
        raise RuntimeError(f"{' '.join(map(str, command))} failed\n{result.stdout}")
    return result


def require_semantic_failure(result, proof_file, theorem):
    """Attribute every reported Lean error to the target theorem and a proof mismatch."""
    if result.returncode == 0:
        raise RuntimeError(f"unexpectedly proved {theorem} against the corrupted RTL")
    lines = proof_file.read_text(encoding="utf-8").splitlines()
    start = next(i for i, line in enumerate(lines, start=1)
                 if re.match(rf"^theorem {re.escape(theorem)}\b", line))
    end = next((i for i, line in enumerate(lines[start:], start=start + 1)
                if re.match(r"^(?:private |protected )?(?:def|example|theorem|end)\b", line)),
               len(lines) + 1)
    diagnostic_lines = (line for line in result.stdout.splitlines()
                        if line.startswith("error: ") or re.search(r":\d+:\d+: error", line))
    pattern = re.compile(r"([\w.]+\.lean):(\d+):\d+:\s*(?:error(?:\([^)]*\))?:\s*)?(.*)$")
    errors = [match.groups() for line in diagnostic_lines if (match := pattern.search(line))]
    mismatches = ("tactic `rfl` failed", "unsolved goals", "counterexample", "not definitionally equal")
    if not errors or any(name != proof_file.name or not start <= int(line) < end
                         or not any(reason in msg.lower() for reason in mismatches)
                         for name, line, msg in errors):
        raise RuntimeError(f"unexpected diagnostic while checking {theorem}\n{result.stdout}")
    print(f"Rejected {theorem} at {proof_file.name}:{errors[0][1]}", flush=True)


def check_mutation(mutation, project):
    for filename in ("lakefile.toml", "lake-manifest.json", "lean-toolchain"):
        shutil.copy2(ROOT / filename, project / filename)
    shutil.copytree(ROOT / "Vault", project / "Vault", ignore=shutil.ignore_patterns("Extracted.lean"))
    shutil.copytree(ROOT / "rtl", project / "rtl")
    rtl = project / "rtl" / mutation.rtl
    original = rtl.read_text(encoding="utf-8")
    if original.count(mutation.original) != 1:
        raise ValueError(f"{mutation.title}: expected exactly one matching RTL expression")
    rtl.write_text(original.replace(mutation.original, mutation.replacement), encoding="utf-8")
    netlist = synthesize(project)
    run(project, sys.executable, ROOT / "tools/import_rtl.py", netlist)
    run(project, "lake", "build", "Vault.Extracted", f"Vault.{mutation.spec}")
    witness = project / "Witness.lean"
    witness.write_text(f"import Vault.Extracted\nimport Vault.{mutation.spec}\nopen Vault\n"
                       + mutation.witness, encoding="utf-8")
    run(project, "lake", "env", "lean", witness.name)
    print(f"{mutation.title}. {mutation.observation}", flush=True)
    # Build dependencies before attributing a failure to the original proof.
    if mutation.proof in {"ControlRefinement", "Wiring"}:
        run(project, "lake", "build", "Vault.Checked")
    result = run(project, "lake", "build", f"Vault.{mutation.proof}", check=False)
    require_semantic_failure(result, project / "Vault" / f"{mutation.proof}.lean", mutation.theorem)


def main():
    for mutation in MUTATIONS:
        with tempfile.TemporaryDirectory(prefix="lean-vault-mutant-") as work:
            check_mutation(mutation, Path(work))


if __name__ == "__main__":
    main()
