# Port emulator_smoke.py: Atari800 -> AltirraBridge

Port zachowuje osiem scenariuszy upstream:

1. bitmap + DLI + VBI,
2. PMG,
3. POKEY tone,
4. joystick,
5. disk read bez napedu,
6. disk read z tymczasowym ATR,
7. CIO text/keyboard,
8. OS-off VBI.

## Zamiana mechanizmow

| Atari800 smoke | AltirraBridge port |
|---|---|
| monitor przez pexpect | Python SDK `altirra_bridge` |
| `BPC` | `bp_set()` / `bp_clear()` |
| `M xxxx` | `peek()` / `peek16()` |
| `ANTIC` | `antic()` |
| `GTIA` | `gtia()` |
| `POKEY` | `pokey()` |
| wstrzykniecie konsoli | `consol(start=True)` |
| wpisanie klawisza | `key("A")` |
| obraz D1 | `mount(0, atr)` |
| `-pal` / `-ntsc` | `config("video", "pal"/"ntsc")` |
| `-xl` | `config("machine", "800XL")` |
| 64 KB | `config("memory", "64K")` |
| optional XL OS ROM | `config("kernel", PATH)` |

Standalone `AltirraBridgeServer` jest uruchamiany z `--pacing=unlimited`.
Proces stderr jest caly czas drenowany przez osobny watek, aby uniknac zablokowania pipe.
