# Architektura

## Trzy warstwy

1. **Wiedza** — `atari-800-skills` i skill `altirra-bridge`.
2. **Build** — MADS / Mad Pascal / zrodlo Atari BASIC.
3. **Dowod dzialania** — AltirraBridgeServer + deterministyczne odczyty stanu.

Przeplyw dla ASM:

```text
prompt AI
  -> AGENTS.md + project skills
  -> src/*.asm
  -> MADS -> XEX + LAB + LST
  -> py65 contract tests (upstream validate.py)
  -> AltirraBridge full-machine tests
  -> PASS / FAIL + stan CPU/RAM/chipow
```

## Instalacja skilli

Upstream jest klonowany do:

```text
C:\Atari8Dev\skills\atari-800-skills
```

Projekt uzywa junctionow:

```text
.agents\skills\atari8bit -> C:\Atari8Dev\skills\atari-800-skills
.agents\skills\mads      -> ...\atari-800-skills\mads   # tylko ASM
```

Skill `altirra-bridge` jest kopiowany przez:

```text
python -m altirra_bridge.install_skills --dest .agents\skills --force
```

Analogiczna struktura powstaje pod `.claude\skills`.
