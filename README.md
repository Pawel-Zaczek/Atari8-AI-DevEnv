# Atari8-AI-DevEnv / Pascal

Mad Pascal + MADS backend + AltirraBridge + skills `atari8bit` and `altirra-bridge`.
Skill `mads` nie jest eksponowany jako glowny skill projektu, aby agent nie zamienial kodu Pascal na ASM bez polecenia.

Instalacja:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-pascal.ps1
```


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

Po pierwszej instalacji wymagane jest jednorazowe logowanie użytkownika:

```powershell
codex
```

i zalogowanie konta GitHub/Copilot w VS Code.

Diagnostyka Codex:

```powershell
codex --version
codex doctor
```

Checker środowiska weryfikuje obecność Codex CLI, rozszerzenia Codex, rozszerzeń Copilot, instrukcji projektu i skills.
