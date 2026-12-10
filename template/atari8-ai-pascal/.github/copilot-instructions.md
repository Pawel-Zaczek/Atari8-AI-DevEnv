# GitHub Copilot instructions — Atari 8-bit Mad Pascal

Read the nearest `AGENTS.md` before editing code.

Target:
- Atari XL/XE
- Mad Pascal is the primary source language
- MADS is only the backend assembler

Use project Agent Skills:
- `atari8bit` for Atari hardware and OS knowledge.
- `altirra-bridge` for emulator automation and tests.

Rules:
- Do not convert Pascal to assembler unless explicitly requested.
- Keep generated source compatible with Mad Pascal.
- Build and run the deterministic AltirraBridge marker test after changes.
- Do not claim correctness based only on compilation.
- On Windows use `py -3`, not `python`.
