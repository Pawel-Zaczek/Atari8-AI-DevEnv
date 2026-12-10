from pathlib import Path
import argparse, subprocess, sys
from bridge_harness import BridgeServer, configure_stock

ap=argparse.ArgumentParser();ap.add_argument('--bridge-exe',type=Path,required=True);ap.add_argument('--basic-rom',type=Path,required=True);ap.add_argument('--source',type=Path,required=True);o=ap.parse_args()
if o.basic_rom.stat().st_size!=8192: raise SystemExit('BASIC ROM must be 8192 bytes')
source=o.source.resolve(); subprocess.run([sys.executable,str(source.parent.parent/'tools'/'validate_basic.py'),str(source)],check=True)
with BridgeServer(o.bridge_exe) as a:
    configure_stock(a,'pal',basic=True)
    a.config('basicrom',str(o.basic_rom.resolve())); a.config('basic','true'); a.cold_reset(); a.frame(180); a.regs()
    # Wpisuj kazda linie tak jak z klawiatury; RETURN jest osobnym zdarzeniem.
    for line in source.read_text(encoding='ascii').splitlines():
        if not line.strip(): continue
        resp=a.type(line); skipped=resp.get('skipped',[])
        if skipped: raise AssertionError(f'characters not typeable: {skipped}')
        a.key('RETURN'); a.frame(4); a.regs()
    a.type('RUN'); a.key('RETURN'); a.frame(120); a.regs()
    marker=a.peek(0x0600,1)[0]
    if marker!=0x2A: raise AssertionError(f'BASIC marker ${marker:02X}, expected $2A')
    print('SCREEN:',a.screen_text())
print('PASS original Atari BASIC through AltirraBridge')
