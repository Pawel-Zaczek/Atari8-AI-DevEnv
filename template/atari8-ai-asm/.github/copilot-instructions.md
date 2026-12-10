# GitHub Copilot instructions — Atari 8-bit ASM

Read the nearest `AGENTS.md` before editing code.

Target:
- Atari 800XL / XL-XE
- NMOS 6502
- PAL by default
- MADS assembler

Use project Agent Skills when relevant:
- `atari8bit` for Atari hardware, OS, graphics, audio and compatibility.
- `mads` for MADS syntax, directives, macros and output formats.
- `altirra-bridge` for emulator automation and deterministic testing.

Rules:
- Do not emit 65C02 or 65816 instructions unless explicitly requested.
- Build after source changes.
- Generate LAB/LST for debug builds.
- Run the smallest applicable AltirraBridge test after changes.
- Do not claim correctness based only on compilation.
- Prefer RAM/register/chip-state assertions over screenshots.
- On Windows use `py -3`, not `python`.
