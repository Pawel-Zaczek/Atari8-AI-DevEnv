# Atari 8-bit ASM AI project

Target: Atari 800XL / XL-XE, NMOS 6502. Default video: PAL. Assembler: MADS.

Build: `..\..\runtime\python\atari8-ai\Scripts\python.exe tools\build.py`
Full machine test: venv Python + `tests\altirra_bridge_smoke.py`.

Available project skills:
- `atari8bit`: hardware, OS, graphics, audio, compatibility.
- `mads`: exact MADS syntax/directives/macros/output.
- `altirra-bridge`: emulator automation, debugger and test API.

Rules:
- Read the narrowest skill reference required by the task.
- Do not use 65C02/65816 instructions unless explicitly requested.
- Generate `.lab` and `.lst` for debug builds.
- After source changes, build and run the smallest deterministic Bridge test.
- Prefer RAM/register assertions over screenshots; screenshots are secondary evidence.


## Codex and GitHub Copilot

This project is designed for both local Codex and GitHub Copilot Agent Mode.
Project skills live under `.agents/skills/`.
Repository-wide Copilot guidance lives in `.github/copilot-instructions.md`.
After changes, use the existing build/test commands instead of inventing a second toolchain.
