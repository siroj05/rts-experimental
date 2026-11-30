"""Bandingkan pathfinding di Central Hill. --koridor menguji dua setelan benturan QTPFS."""

import argparse
from datetime import datetime
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[1]
OMIT = ["LuaRules/Gadgets/mulai_skenario.lua", "LuaRules/Gadgets/deathmatch.lua", "LuaRules/Gadgets/perebutan_titik.lua"]


def run_case(name, count, backend, corridor, overrides):
    result = subprocess.run(
        [sys.executable, "tools/uji_visual.py", "uji/bukit-1v1.txt", name,
         "--hook", "tools/uji_visual/pathfinding.lua", "--opsi", "lawanuji=0", f"uji_pathfinding={count}",
         f"uji_koridor={int(corridor)}", "--lebar", "1280", "--tinggi", "800",
         "--cfg", "UnitIconDist=1000", "EdgeMoveWidth=0", "--batas", "125", *overrides], cwd=ROOT,
    )
    log_path = ROOT / ".cache/uji-visual" / name / "uji.log"
    log = log_path.read_text(encoding="utf-8", errors="replace") if log_path.is_file() else ""
    for line in log.splitlines():
        if "PATH_UJI " in line:
            print(line, flush=True)
    engine = re.search(r"\[IPathManager::GetInstance\] using (HAPFS|QTPFS)", log)
    valid = (result.returncode == 0 and engine is not None and engine[1] == backend
             and f"PATH_UJI SELESAI jumlah={count} hidup={count} " in log
             and "PATH_UJI GAGAL" not in log)
    if not valid:
        print(f"Hasil tidak lengkap: {name}", flush=True)
    return valid


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jumlah", type=int, choices=(50, 200), action="append")
    parser.add_argument("--mesin", choices=("QTPFS", "HAPFS"), action="append")
    parser.add_argument("--koridor", action="store_true", help="bandingkan benturan bawaan dan setelan BAR di celah 8 m")
    args = parser.parse_args()
    if args.koridor and args.mesin:
        parser.error("--koridor sudah menggunakan QTPFS untuk kedua varian")
    run = datetime.now().strftime("pathfinding-%Y%m%d-%H%M%S")
    with TemporaryDirectory() as temp:
        prior_modrules = Path(temp) / "modrules.lua"
        prior_modrules.write_text("return {system = {pathFinderSystem = 1}}\n", encoding="ascii")
        if args.koridor:
            cases = [("koridor-bawaan", "QTPFS", ["--modrules", str(prior_modrules)]),
                     ("koridor-bar", "QTPFS", [])]
        else:
            cases = [(engine.lower(), engine, ["gamedata/modrules.lua"] if engine == "HAPFS"
                      else ["--modrules", str(prior_modrules)])
                     for engine in args.mesin or ("HAPFS", "QTPFS")]
        results = [run_case(f"{run}-{label}-{count}", count, engine, args.koridor, ["--tanpa", *OMIT, *flags])
                   for count in args.jumlah or (50, 200) for label, engine, flags in cases]
    return 0 if all(results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
