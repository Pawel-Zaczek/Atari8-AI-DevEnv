# GitHub Copilot instructions — Original Atari BASIC

Read the nearest `AGENTS.md` before editing code.

Target:
- Atari 800XL
- 64 KB
- PAL
- original Atari BASIC ROM

Use project Agent Skills:
- `atari8bit` for Atari hardware and OS knowledge.
- `altirra-bridge` for emulator automation and tests.

Rules:
- Generated program source must remain stock Atari BASIC.
- Line numbers are mandatory.
- Do not use Altirra BASIC or Turbo BASIC XL extensions.
- Do not emit assembler unless explicitly requested.
- Validate the BAS source and run it through the original interpreter with AltirraBridge.
- Do not claim correctness based only on static validation.
- On Windows use `py -3`, not `python`.
