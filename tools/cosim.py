"""Drive the original Verilog with vectors from the independent Lean specification."""

from pathlib import Path
import shutil
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]


def main():
    iverilog = shutil.which("iverilog")
    vvp = shutil.which("vvp")
    if not iverilog or not vvp:
        raise SystemExit("Install Icarus Verilog and put iverilog and vvp on PATH.")
    subprocess.run(["lake", "build", "Vault.Spec"], cwd=ROOT, check=True)
    with tempfile.TemporaryDirectory(prefix="calibration-vault-cosim-") as temp:
        work = Path(temp)
        vectors = work / "vectors.txt"
        with vectors.open("wb") as out:
            subprocess.run(["lake", "env", "lean", "--run", "tests/Vectors.lean"],
                           cwd=ROOT, stdout=out, check=True)
        with vectors.open("rb") as stream:
            cycles = sum(1 for _ in stream)
        # 45 directed edges, 13 single-bit sequences, 78 double-bit sequences and 4096 random edges.
        if cycles != 45 + 13 * 4 + 78 * 5 + 4096:
            raise ValueError(f"incomplete stimulus: {cycles} edges")
        rtl = sorted((ROOT / "rtl").glob("*.v"))
        subprocess.run([iverilog, "-g2012", "-s", "tb", "-o", "sim.vvp",
                        *rtl, ROOT / "tests/tb.sv"], cwd=work, check=True)
        subprocess.run([vvp, "sim.vvp"], cwd=work, check=True)


if __name__ == "__main__":
    main()
