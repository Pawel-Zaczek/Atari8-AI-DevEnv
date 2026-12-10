# Atari8-AI-DevEnv / Basic

Oryginalny Atari BASIC sterowany przez AltirraBridge. Zrodlo `.bas` jest wpisywane do prawdziwego interpretera jako klawisze, wiec tokenizacja i wykonanie odbywaja sie wewnatrz Atari BASIC.

Wymagany legalnie posiadany 8 KB ROM BASIC:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-basic.ps1 -BasicRom C:\ROMs\ATARIBAS.ROM
```

Bridge konfiguruje `basicrom` bez recznego Firmware Managera.
Skills: `atari8bit` i `altirra-bridge`. Skill `mads` nie jest instalowany.
