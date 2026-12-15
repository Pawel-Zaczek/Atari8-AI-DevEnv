# Atari8-AI-DevEnv / Pascal

Kompletne środowisko AI do programowania Atari XL/XE w Mad Pascal, z MADS jako backendem, AltirraBridge, Codex i GitHub Copilot.

## Instalacja krok po kroku

### 1. Wymagania

- Windows 10/11 x64.
- Dostęp do Internetu.
- PowerShell 5.1 lub nowszy.
- Zalecany winget.
- Prawo zapisu do C:\Atari8Dev.

Jeśli zapis do C:\Atari8Dev jest blokowany, uruchom PowerShell jako administrator.

### 2. Pobierz gałąź Pascal

Najpierw przejdź do zwykłego katalogu roboczego. **Nie klonuj repozytorium w `C:\Windows\System32`.**

~~~powershell
New-Item -ItemType Directory -Force C:\Atari8Setup | Out-Null
Set-Location C:\Atari8Setup
~~~


~~~powershell
git clone --branch Pascal --single-branch https://github.com/Pawel-Zaczek/Atari8-AI-DevEnv.git Atari8-AI-Pascal
cd Atari8-AI-Pascal
~~~

Jeśli nie masz Git, pobierz ZIP gałęzi Pascal z GitHub, rozpakuj go i otwórz PowerShell w rozpakowanym katalogu.

### 3. Uruchom instalator

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-pascal.ps1
~~~

Aby po instalacji automatycznie otworzyć VS Code:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-pascal.ps1 -OpenVSCode
~~~

### 4. Co instaluje skrypt

- Git, Python i VS Code, jeśli ich brakuje.
- Node.js LTS, jeśli jest potrzebny.
- Codex CLI.
- Rozszerzenie VS Code openai.chatgpt jest instalowane dla Codex. GitHub Copilot Chat/Agent jest wbudowany w VS Code 1.116+ i nie jest instalowany z Marketplace.
- Mad Pascal.
- MADS jako backend assemblera.
- AltirraBridgeServer i AltirraSDL.
- Repozytorium ilmenit/atari-800-skills.
- Python venv i Python SDK AltirraBridge.
- Skills: atari8bit i altirra-bridge.
- Starter projektu Pascal.

Skill mads nie jest eksponowany jako główny skill projektu, aby agent nie przepisywał kodu Pascal na assembler bez polecenia.

### 5. Sprawdź wynik instalacji

Checker uruchamia się automatycznie. Możesz go uruchomić ponownie:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\check-atari8-ai-pascal.ps1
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
cd C:\Atari8Dev\projects\atari8-ai-pascal
code .
~~~

### 9. Zbuduj program ręcznie

~~~powershell
..\..\runtime\python\atari8-ai\Scripts\python.exe tools\build_pascal.py
~~~

W VS Code użyj `Ctrl+Shift+B` (zadanie `Pascal: Build`). `Terminal > Run Task` udostępnia też `Pascal: Run` (buduje i otwiera XEX w AltirraSDL) oraz `Pascal: Smoke` (buduje i sprawdza marker RAM przez Bridge).

Po zbudowaniu możesz też uruchomić emulator z terminala projektu:

~~~powershell
..\..\runtime\python\atari8-ai\Scripts\python.exe tools\run_gui.py build\main.xex
~~~

Pipeline:

~~~text
main.pas
  -> mp.exe
  -> main.a65
  -> mads.exe
  -> main.xex
~~~

### 10. Uruchom weryfikację AltirraBridge

W VS Code wybierz `Terminal > Run Task > Pascal: Smoke`. Checker całej instalacji uruchom z katalogu pobranego repozytorium poleceniem `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\check-atari8-ai-pascal.ps1`.

Checker sprawdza między innymi build programu i deterministyczny marker RAM.

## Integracja AI

Projekt używa:

~~~text
AGENTS.md
.github\copilot-instructions.md
.agents\skills\atari8bit
.agents\skills\altirra-bridge
~~~

oraz odpowiedników skills pod .claude\skills\.

## Ponowna instalacja

`-Force` usuwa i odtwarza `C:\Atari8Dev\projects\atari8-ai-pascal`. Zapisz własny kod przed użyciem i wróć do katalogu pobranej gałęzi:

~~~powershell
Set-Location C:\Atari8Setup\Atari8-AI-Pascal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-pascal.ps1 -Force
~~~

Z automatycznym otwarciem VS Code:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-pascal.ps1 -Force -OpenVSCode
~~~


## GitHub Copilot w nowych wersjach VS Code

Od VS Code 1.116 GitHub Copilot Chat/Agent jest wbudowany w VS Code. Instalator nie instaluje starego rozszerzenia `github.copilot-chat` z Marketplace. Wymagane jest aktualne VS Code oraz zalogowanie konta GitHub przez ikonę **Accounts**.
