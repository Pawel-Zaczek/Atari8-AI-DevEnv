from pathlib import Path
import os, shutil, subprocess
ROOT=Path(__file__).resolve().parents[1]; MP=Path(os.environ.get('MAD_PASCAL_ROOT',r'C:\Atari8Dev\tools\Mad-Pascal'))
def f(root,name,env):
 p=Path(os.environ.get(env,''));
 if p.is_file(): return p
 h=list(root.rglob(name)); return h[0] if h else None
mp=f(MP,'mp.exe','MAD_PASCAL'); mads=f(Path(r'C:\Atari8Dev\tools\MADS'),'mads.exe','MADS')
if not mp or not mads: raise SystemExit('Brak mp.exe lub mads.exe')
out=ROOT/'build';work=out/'work';shutil.rmtree(work,ignore_errors=True);work.mkdir(parents=True);shutil.copy2(ROOT/'src'/'main.pas',work/'main.pas')
r=subprocess.run([str(mp),'main.pas',f'-ipath:{MP/"lib"}',f'-ipath:{MP/"blibs"}'],cwd=work)
if r.returncode: raise SystemExit(r.returncode)
a65=work/'main.a65';xex=out/'main.xex';r=subprocess.run([str(mads),str(a65),'-x',f'-i:{MP/"base"}',f'-o:{xex}'],cwd=work)
if r.returncode or not xex.is_file(): raise SystemExit(r.returncode or 1)
print('OK:',xex)
