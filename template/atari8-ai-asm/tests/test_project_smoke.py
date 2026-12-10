from pathlib import Path
import argparse
from bridge_harness import BridgeServer, configure_stock

p=argparse.ArgumentParser();p.add_argument("--bridge-exe",type=Path,required=True);p.add_argument("--xex",type=Path,required=True);a=p.parse_args()
with BridgeServer(a.bridge_exe) as br:
    configure_stock(br,"pal")
    br.boot(str(a.xex.resolve())); br.frame(180); br.regs()
    marker=br.peek(0x0600,1)[0]
    if marker != 0x2A: raise SystemExit(f"marker=$%02X, expected $2A"%marker)
print("PASS project marker")
