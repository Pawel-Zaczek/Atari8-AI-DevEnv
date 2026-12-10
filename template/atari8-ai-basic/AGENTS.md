# Original Atari BASIC AI project
Target: Atari 800XL, 64 KB, PAL, original Atari BASIC ROM.
Skills: `atari8bit`, `altirra-bridge`.
Generated source must remain stock Atari BASIC. Line numbers are mandatory. Do not use Altirra BASIC or Turbo BASIC XL extensions. Hardware knowledge may come from atari8bit, but output stays BASIC unless ASM is explicitly requested.
Test by typing the program through AltirraBridge into the original interpreter and checking deterministic RAM state.


## Codex and GitHub Copilot

This project is designed for both local Codex and GitHub Copilot Agent Mode.
Project skills live under `.agents/skills/`.
Repository-wide Copilot guidance lives in `.github/copilot-instructions.md`.
After changes, use the existing build/test commands instead of inventing a second toolchain.
