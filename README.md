# Atari8-AI-DevEnv

Nowe, niezalezne srodowisko programistyczne Atari 8-bit nastawione na prace z agentami AI.
Nie modyfikuje projektu `PaulusZaqu/Atari8-DevEnv`.

Projekt integruje dwa upstreamy:

- `ilmenit/atari-800-skills` — wiedza domenowa Atari 8-bit i MADS,
- `ilmenit/AltirraSDL` / AltirraBridge — programowalne testy pelnej maszyny.

## Galezie

| Galaz | Zastosowanie | Skills |
|---|---|---|
| `ASM` | MADS / 6502 + rozbudowane testy AltirraBridge | `atari8bit`, `mads`, `altirra-bridge` |
| `Pascal` | Mad Pascal + MADS backend | `atari8bit`, `altirra-bridge` |
| `Basic` | oryginalny Atari BASIC | `atari8bit`, `altirra-bridge` |

## Docelowy katalog lokalny

```text
C:\Atari8Dev\
├── tools\
├── skills\
│   └── atari-800-skills\
├── runtime\
│   └── python\atari8-ai\
└── projects\
```

## Skills i AI

Instalatory tworza projektowe katalogi:

```text
.agents\skills\
.claude\skills\
```

i lacza do nich tylko potrzebne skille. `AGENTS.md` pozostaje krotkim opisem projektu;
wiedza o Atari, MADS i AltirraBridge pochodzi ze skilli.

## AltirraBridge zamiast Atari800 smoke tests

Scenariusze z `ilmenit/atari-800-skills/scripts/emulator_smoke.py` zostaly przeniesione
na Python SDK AltirraBridge. Nie wymagaja `pexpect` ani emulatora Atari800.
Testy steruja `AltirraBridgeServer` bezposrednio i odczytuja CPU/RAM/ANTIC/GTIA/POKEY.

Zobacz `docs/ARCHITECTURE.md` i `docs/ALTIRRABRIDGE_PORT.md`.
