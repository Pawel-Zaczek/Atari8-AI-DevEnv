# Atari8-AI-DevEnv / Basic

Oryginalny Atari BASIC sterowany przez AltirraBridge. Zrodlo `.bas` jest wpisywane do prawdziwego interpretera jako klawisze, wiec tokenizacja i wykonanie odbywaja sie wewnatrz Atari BASIC.

Wymagany legalnie posiadany 8 KB ROM BASIC:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-basic.ps1 -BasicRom C:\ROMs\ATARIBAS.ROM
```

Bridge konfiguruje `basicrom` bez recznego Firmware Managera.
Skills: `atari8bit` i `altirra-bridge`. Skill `mads` nie jest instalowany.


## Codex i GitHub Copilot

Instalator przygotowuje lokalne narzędzia AI:

- Node.js LTS, jeśli nie jest jeszcze dostępny,
- Codex CLI przez `npm install -g @openai/codex@latest`,
- oficjalne rozszerzenie VS Code `openai.chatgpt`,
- `GitHub.copilot`,
- `GitHub.copilot-chat`,
- projektowe `AGENTS.md`,
- `.github/copilot-instructions.md`,
- projektowe Agent Skills w `.agents/skills/`.

Po pierwszej instalacji wymagane jest jednorazowe logowanie:

```powershell
codex
```

oraz zalogowanie GitHub/Copilot w VS Code.

Diagnostyka:

```powershell
codex --version
codex doctor
```
