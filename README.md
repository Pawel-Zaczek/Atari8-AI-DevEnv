# Atari8-AI-DevEnv / Basic

Kompletne środowisko AI do programowania w oryginalnym Atari BASIC uruchamianym w Altirrze i sterowanym przez AltirraBridge.

Źródło .bas jest wpisywane do prawdziwego interpretera, więc tokenizacja i wykonanie odbywają się wewnątrz Atari BASIC.

## Instalacja krok po kroku

### 1. Wymagania

- Windows 10/11 x64.
- Dostęp do Internetu.
- PowerShell 5.1 lub nowszy.
- Zalecany winget.
- Prawo zapisu do C:\Atari8Dev.
- Legalnie posiadany obraz ROM Atari BASIC o rozmiarze dokładnie 8192 bajtów.

Repozytorium nie zawiera ROM-u Atari BASIC.

### 2. Przygotuj ROM Atari BASIC

Przykładowa lokalizacja:

~~~text
C:\ROMs\ATARIBAS.ROM
~~~

Sprawdź rozmiar:

~~~powershell
(Get-Item C:\ROMs\ATARIBAS.ROM).Length
~~~

Oczekiwany wynik:

~~~text
8192
~~~

### 3. Pobierz gałąź Basic

Najpierw przejdź do zwykłego katalogu roboczego. **Nie klonuj repozytorium w `C:\Windows\System32`.**

~~~powershell
New-Item -ItemType Directory -Force C:\Atari8Setup | Out-Null
Set-Location C:\Atari8Setup
~~~


~~~powershell
git clone --branch Basic --single-branch https://github.com/Pawel-Zaczek/Atari8-AI-DevEnv.git Atari8-AI-Basic
cd Atari8-AI-Basic
~~~

Jeśli nie masz Git, pobierz ZIP gałęzi Basic z GitHub, rozpakuj go i otwórz PowerShell w rozpakowanym katalogu.

### 4. Uruchom instalator

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-basic.ps1 -BasicRom C:\ROMs\ATARIBAS.ROM
~~~

Aby po instalacji automatycznie otworzyć VS Code:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-basic.ps1 -BasicRom C:\ROMs\ATARIBAS.ROM -OpenVSCode
~~~

Instalator kopiuje ROM do:

~~~text
C:\Atari8Dev\roms\ATARIBAS.ROM
~~~

i konfiguruje Bridge przez klucz basicrom. Test Bridge nie wymaga ręcznego otwierania Firmware Managera. Zadanie uruchamiające GUI wymaga jednorazowego wskazania ROM-u w AltirraSDL.

### 5. Co instaluje skrypt

- Git, Python i VS Code, jeśli ich brakuje.
- Node.js LTS, jeśli jest potrzebny.
- Codex CLI.
- Rozszerzenie VS Code openai.chatgpt jest instalowane dla Codex. GitHub Copilot Chat/Agent jest wbudowany w VS Code 1.116+ i nie jest instalowany z Marketplace.
- AltirraBridgeServer i AltirraSDL.
- Repozytorium ilmenit/atari-800-skills.
- Python venv i Python SDK AltirraBridge.
- Skills: atari8bit i altirra-bridge.
- Starter BASIC.

Instalator waliduje źródło, uruchamia program w oryginalnym interpreterze Atari BASIC i sprawdza deterministyczny marker RAM.

### 6. Sprawdź wynik instalacji

Checker uruchamia się automatycznie. Możesz go uruchomić ponownie:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\check-atari8-ai-basic.ps1
~~~

Oczekiwany wynik końcowy:

~~~text
WYNIK: PASS
~~~

### 7. Zaloguj Codex

~~~powershell
codex
~~~

Przy pierwszym uruchomieniu wykonaj logowanie do ChatGPT.

Diagnostyka:

~~~powershell
codex --version
codex doctor
~~~

### 8. Zaloguj GitHub Copilot

Otwórz VS Code, wybierz ikonę Accounts i zaloguj się do GitHub. GitHub Copilot Chat/Agent jest wbudowany w VS Code 1.116+. Instalator jedynie sprawdza wersję VS Code; logowanie do GitHub pozostaje interaktywne.

### 9. Otwórz starter projektu

~~~powershell
cd C:\Atari8Dev\projects\atari8-ai-basic
code .
~~~

### 10. Edytuj i waliduj program BASIC

Źródło startowe:

~~~text
src\main.bas
~~~

Walidacja:

~~~powershell
..\..\runtime\python\atari8-ai\Scripts\python.exe tools\validate_basic.py src\main.bas
~~~

Uruchomienie przez AltirraBridge:

~~~powershell
..\..\runtime\python\atari8-ai\Scripts\python.exe tools\run_basic_bridge.py
~~~

Program jest wpisywany przez emulowaną klawiaturę do oryginalnego interpretera, a test sprawdza wynik działania przez RAM.

W VS Code `Ctrl+Shift+B` uruchamia `BASIC: Validate`. W `Terminal > Run Task` dostępne są `BASIC: Test Bridge` oraz `BASIC: Run in Altirra`. Zadanie GUI używa opcji AltirraSDL `--runbas`; w oknie emulatora trzeba wcześniej wybrać własny ROM Atari BASIC jako firmware BASIC. Zadanie Bridge ustawia ROM automatycznie przez `basicrom`.

Po skonfigurowaniu ROM-u w GUI możesz uruchomić program również z terminala projektu:

~~~powershell
..\..\runtime\python\atari8-ai\Scripts\python.exe tools\run_basic_gui.py
~~~

## Integracja AI

Projekt używa:

~~~text
AGENTS.md
.github\copilot-instructions.md
.agents\skills\atari8bit
.agents\skills\altirra-bridge
~~~

Skill mads nie jest instalowany w module BASIC.

## Ponowna instalacja

`-Force` usuwa i odtwarza `C:\Atari8Dev\projects\atari8-ai-basic`. Zapisz własny kod przed użyciem. Ponowna instalacja wymaga też wskazania ROM-u i uruchomienia instalatora z katalogu pobranej gałęzi:

~~~powershell
Set-Location C:\Atari8Setup\Atari8-AI-Basic
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-basic.ps1 -BasicRom C:\ROMs\ATARIBAS.ROM -Force
~~~

Z automatycznym otwarciem VS Code:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-basic.ps1 -BasicRom C:\ROMs\ATARIBAS.ROM -Force -OpenVSCode
~~~


## GitHub Copilot w nowych wersjach VS Code

Od VS Code 1.116 GitHub Copilot Chat/Agent jest wbudowany w VS Code. Instalator nie instaluje starego rozszerzenia `github.copilot-chat` z Marketplace. Wymagane jest aktualne VS Code oraz zalogowanie konta GitHub przez ikonę **Accounts**.
