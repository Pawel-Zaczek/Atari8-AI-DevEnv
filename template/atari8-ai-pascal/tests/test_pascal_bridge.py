from pathlib import Path
import argparse
from bridge_harness import BridgeServer, configure_stock
p=argparse.ArgumentParser();p.add_argument('--bridge-exe',type=Path,required=True);p.add_argument('--xex',type=Path,required=True);o=p.parse_args()
with BridgeServer(o.bridge_exe) as a:
 configure_stock(a,'pal');a.boot(str(o.xex.resolve()));a.frame(180);a.regs();v=a.peek(0x600,1)[0]
 if v!=0x2A: raise SystemExit(f'marker ${v:02X}, expected $2A')
print('PASS Pascal Bridge marker')
