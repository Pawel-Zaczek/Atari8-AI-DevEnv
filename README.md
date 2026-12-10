# Atari8-AI-DevEnv / ASM

Kompletne srodowisko AI do Atari XL/XE + MADS + AltirraBridge.

## Instalacja

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-asm.ps1
```

Instalator:

- instaluje/sprawdza Git, Python i VS Code,
- pobiera aktualny MADS,
- pobiera AltirraBridgeServer i AltirraSDL,
- klonuje `ilmenit/atari-800-skills`,
- tworzy venv i instaluje Python SDK AltirraBridge + wymagania skills,
- laczy skille `atari8bit`, `mads`, `altirra-bridge` do `.agents/skills` i `.claude/skills`,
- buduje starter,
- uruchamia test markera RAM,
- uruchamia przeniesiona macierz `emulator_smoke.py` przez AltirraBridge dla PAL i NTSC.

Upstreamowy `scripts/validate.py` jest walidowany osobnym jobem CI na dokladnie tym commitcie MADS, ktory przypina sam projekt `atari-800-skills`. Nie blokuje on lokalnej instalacji opartej na aktualnym MADS.

Opcjonalny oryginalny XL OS ROM:

```powershell
.\install-atari8-ai-asm.ps1 -XLROM C:\ROMs\ATARIXL.ROM
```

Bez `-XLROM` testy dzialaja na firmware dostarczonym przez Altirre; wynik nie jest wtedy deklaracja zgodnosci z konkretnym oryginalnym ROM-em.
