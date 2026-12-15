# Atari8-AI-DevEnv / ASM

Kompletne środowisko AI do programowania Atari XL/XE w assemblerze 6502 z użyciem MADS, AltirraBridge, Codex i GitHub Copilot.

## Instalacja krok po kroku

### 1. Wymagania

- Windows 10/11 x64.
- Dostęp do Internetu.
- PowerShell 5.1 lub nowszy.
- Zalecany winget.
- Prawo zapisu do C:\Atari8Dev.

Jeśli zapis do C:\Atari8Dev jest blokowany, uruchom PowerShell jako administrator.

### 2. Pobierz gałąź ASM

Najpierw przejdź do zwykłego katalogu roboczego. **Nie klonuj repozytorium w `C:\Windows\System32`.**

~~~powershell
New-Item -ItemType Directory -Force C:\Atari8Setup | Out-Null
Set-Location C:\Atari8Setup
~~~


~~~powershell
git clone --branch ASM --single-branch https://github.com/Pawel-Zaczek/Atari8-AI-DevEnv.git Atari8-AI-ASM
cd Atari8-AI-ASM
~~~

Jeśli nie masz Git, pobierz ZIP gałęzi ASM z GitHub, rozpakuj go i otwórz PowerShell w rozpakowanym katalogu.

### 3. Uruchom instalator

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-asm.ps1
~~~

Aby po instalacji automatycznie otworzyć VS Code:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-asm.ps1 -OpenVSCode
~~~

Opcjonalnie możesz wskazać legalnie posiadany oryginalny XL OS ROM:

~~~powershell
.\install-atari8-ai-asm.ps1 -XLROM C:\ROMs\ATARIXL.ROM
~~~

Bez -XLROM testy działają na firmware dostarczonym przez Altirrę.

### 4. Co instaluje skrypt

- Git, Python i VS Code, jeśli ich brakuje.
- Node.js LTS, jeśli jest potrzebny.
- Codex CLI przez @openai/codex@latest.
- Rozszerzenie VS Code openai.chatgpt jest instalowane dla Codex. GitHub Copilot Chat/Agent jest wbudowany w VS Code 1.116+ i nie jest instalowany z Marketplace.
- Aktualny MADS.
- AltirraBridgeServer i AltirraSDL.
- Repozytorium ilmenit/atari-800-skills.
- Python venv i Python SDK AltirraBridge.
- Skills: atari8bit, mads i altirra-bridge.
- Starter projektu ASM.

Instalator buduje też przykładowy XEX i uruchamia testy AltirraBridge dla PAL i NTSC.

### 5. Sprawdź wynik instalacji

Checker uruchamia się automatycznie. Możesz go uruchomić ponownie:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\check-atari8-ai-asm.ps1
~~~

Z własnym XL OS ROM:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\check-atari8-ai-asm.ps1 -XLROM C:\ROMs\ATARIXL.ROM
~~~

Oczekiwany wynik końcowy:

~~~text
WYNIK: PASS
~~~

### 6. Zaloguj Codex

~~~powershell
codex
~~~

Przy pierwszym uruchomieniu wykonaj logowanie do ChatGPT.

Diagnostyka:

~~~powershell
codex --version
codex doctor
~~~

### 7. Zaloguj GitHub Copilot

Otwórz VS Code, wybierz ikonę Accounts i zaloguj się do GitHub. GitHub Copilot Chat/Agent jest wbudowany w VS Code 1.116+. Instalator jedynie sprawdza wersję VS Code; logowanie do GitHub pozostaje interaktywne.

### 8. Otwórz starter projektu

~~~powershell
cd C:\Atari8Dev\projects\atari8-ai-asm
code .
~~~

### 9. Zbuduj program ręcznie

~~~powershell
..\..\runtime\python\atari8-ai\Scripts\python.exe tools\build.py
~~~

W VS Code użyj `Ctrl+Shift+B` (zadanie `ASM: Build`). `Terminal > Run Task` udostępnia też `ASM: Run` (buduje i otwiera XEX w AltirraSDL) oraz `ASM: Smoke` (buduje i sprawdza marker RAM przez Bridge).

Po zbudowaniu możesz też uruchomić emulator z terminala projektu:

~~~powershell
..\..\runtime\python\atari8-ai\Scripts\python.exe tools\run_gui.py build\main.xex
~~~

Wynik:

~~~text
build\main.xex
build\main.lab
build\main.lst
~~~

### 10. Uruchom testy

W VS Code wybierz `Terminal > Run Task > ASM: Smoke`. Checker całej instalacji uruchom z katalogu pobranego repozytorium poleceniem `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\check-atari8-ai-asm.ps1`.

Pełny port upstreamowego emulator_smoke.py znajduje się w tests\altirra_bridge_smoke.py i obejmuje PAL oraz NTSC.

## Integracja AI

Projekt udostępnia:

~~~text
AGENTS.md
.github\copilot-instructions.md
.agents\skills\atari8bit
.agents\skills\mads
.agents\skills\altirra-bridge
~~~

oraz odpowiedniki skills pod .claude\skills\.

## Ponowna instalacja

`-Force` usuwa i odtwarza `C:\Atari8Dev\projects\atari8-ai-asm`. Zapisz własny kod przed użyciem i wróć do katalogu pobranej gałęzi:

~~~powershell
Set-Location C:\Atari8Setup\Atari8-AI-ASM
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-asm.ps1 -Force
~~~

Z automatycznym otwarciem VS Code:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-asm.ps1 -Force -OpenVSCode
~~~
