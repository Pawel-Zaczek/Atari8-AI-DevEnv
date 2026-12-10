from pathlib import Path
import re,sys
p=Path(sys.argv[1] if len(sys.argv)>1 else 'src/main.bas');text=p.read_text(encoding='ascii');last=-1
for n,line in enumerate(text.splitlines(),1):
 if not line.strip(): continue
 m=re.match(r'^(\d+)\s+.+$',line)
 if not m: raise SystemExit(f'line {n}: missing Atari BASIC line number')
 num=int(m.group(1));
 if not 0<=num<=32767 or num<=last: raise SystemExit(f'line {n}: invalid line number')
 last=num
for word in ('WHILE','WEND','ELSE','DPOKE','HEX$','MOVE'):
 if re.search(rf'\b{re.escape(word)}\b',text,re.I): raise SystemExit(f'non-stock Atari BASIC token: {word}')
print('OK: stock Atari BASIC source')
