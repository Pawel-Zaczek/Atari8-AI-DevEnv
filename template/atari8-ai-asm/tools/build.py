from pathlib import Path
import os, subprocess
ROOT=Path(__file__).resolve().parents[1]
m=Path(os.environ.get("MADS",""))
if not m.is_file():
    h=list(Path(r"C:\Atari8Dev\tools\MADS").rglob("mads.exe")); m=h[0] if h else None
if not m: raise SystemExit("Brak mads.exe")
out=ROOT/"build"/"main.xex"; out.parent.mkdir(parents=True,exist_ok=True)
cmd=[str(m),str(ROOT/"src"/"main.asm"),f"-o:{out}",f"-t:{ROOT/'build'/'main.lab'}",f"-l:{ROOT/'build'/'main.lst'}","-bc","-u"]
print("BUILD:",subprocess.list2cmdline(cmd)); r=subprocess.run(cmd)
if r.returncode or not out.is_file(): raise SystemExit(r.returncode or 1)
print("OK:",out)
