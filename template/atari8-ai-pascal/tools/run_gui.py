"""Launch the built XEX in AltirraSDL."""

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
    raise SystemExit("Nie znaleziono AltirraSDL. Sprawdz instalacje Pascal.")


def main():
    image = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("build/main.xex")
    if not image.is_absolute():
        image = PROJECT / image
    image = image.resolve()
    if not image.is_file():
        raise SystemExit(f"Brak pliku XEX: {image}. Najpierw wykonaj Pascal: Build.")
    command = [str(find_emulator()), "--hardware", "800xl", "--memsize", "64K",
               "--pal", "--nobasic", "--run", str(image)]
    subprocess.Popen(command, cwd=PROJECT)
    print(f"Uruchomiono AltirraSDL: {image}")


if __name__ == "__main__":
    main()
