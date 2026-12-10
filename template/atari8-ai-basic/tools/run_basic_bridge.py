from pathlib import Path
import os, subprocess, sys
ROOT=Path(__file__).resolve().parents[1]
bridge=Path(os.environ.get('ALTIRRA_BRIDGE_EXE',r'C:\Atari8Dev\tools\AltirraBridge\AltirraBridgeServer.exe'))
if not bridge.is_file():
 h=list(Path(r'C:\Atari8Dev\tools\AltirraBridge').rglob('AltirraBridgeServer.exe'));bridge=h[0] if h else None
rom=Path(os.environ.get('ATARI_BASIC_ROM',r'C:\Atari8Dev\roms\ATARIBAS.ROM'))
if not bridge or not rom.is_file(): raise SystemExit('Brak Bridge lub ATARIBAS.ROM')
cmd=[sys.executable,str(ROOT/'tests'/'test_basic_bridge.py'),'--bridge-exe',str(bridge),'--basic-rom',str(rom),'--source',str(ROOT/'src'/'main.bas')]
raise SystemExit(subprocess.run(cmd).returncode)
