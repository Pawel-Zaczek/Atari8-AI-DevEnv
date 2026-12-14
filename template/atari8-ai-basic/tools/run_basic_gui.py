"""Validate and open an Atari BASIC program in AltirraSDL."""

import os
import subprocess
import sys
from pathlib import Path


PROJECT = Path(__file__).resolve().parents[1]
INSTALL_ROOT = PROJECT.parents[1]


def find_emulator():
    configured = os.environ.get("ATARI_EMULATOR")
    if configured and Path(configured).is_file():
        return Path(configured)
    tools = INSTALL_ROOT / "tools" / "AltirraSDL"
    for name in ("AltirraSDL.exe", "Altirra64.exe", "Altirra.exe"):
        match = next(tools.rglob(name), None)
        if match:
            return match
    raise SystemExit("Nie znaleziono AltirraSDL. Sprawdz instalacje BASIC.")


def main():
    source = PROJECT / "src" / "main.bas"
    rom = Path(os.environ.get("ATARI_BASIC_ROM", INSTALL_ROOT / "roms" / "ATARIBAS.ROM"))
    if not rom.is_file() or rom.stat().st_size != 8192:
        raise SystemExit(f"Brak poprawnego ROM Atari BASIC (8192 bajtow): {rom}")
    subprocess.run([sys.executable, str(PROJECT / "tools" / "validate_basic.py"), str(source)], check=True)
    command = [str(find_emulator()), "--hardware", "800xl", "--memsize", "64K",
               "--pal", "--basic", "--hdpath", str(source.parent), "--runbas", str(source)]
    subprocess.Popen(command, cwd=PROJECT)
    print(f"Uruchomiono AltirraSDL: {source}")
    print("W AltirraSDL wybierz wlasny ROM Atari BASIC jako firmware BASIC, jesli nie zostal jeszcze skonfigurowany.")


if __name__ == "__main__":
    main()
