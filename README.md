# Atari8-AI-DevEnv

Środowisko programistyczne Atari 8-bit przygotowane do pracy z Codex, GitHub Copilot, pakietem atari-800-skills oraz AltirraBridge.

## Moduły

| Gałąź | Zastosowanie | Główne narzędzia |
|---|---|---|
| ASM | assembler 6502 | MADS + AltirraBridge |
| Pascal | Mad Pascal | Mad Pascal + MADS + AltirraBridge |
| Basic | oryginalny Atari BASIC | Atari BASIC ROM + AltirraBridge |

Gałąź `main` zawiera instrukcję wyboru modułu. Instalatory i szablony projektów znajdują się w gałęziach `ASM`, `Pascal` i `Basic`.

## Instalacja krok po kroku

### 1. Wymagania

- Windows 10 lub Windows 11 x64.
- Dostęp do Internetu.
- PowerShell 5.1 lub nowszy.
- Zalecany winget.
- Prawo zapisu do C:\Atari8Dev.

Jeśli zapis do C:\Atari8Dev jest blokowany, uruchom PowerShell jako administrator.

Git nie musi być wcześniej zainstalowany, jeśli repozytorium pobierzesz jako ZIP. Instalatory potrafią doinstalować Git, Python, VS Code i Node.js.

### 2. Wybierz moduł i pobierz właściwą gałąź

Najpierw przejdź do zwykłego katalogu roboczego. **Nie klonuj repozytorium w `C:\Windows\System32`.**

~~~powershell
New-Item -ItemType Directory -Force C:\Atari8Setup | Out-Null
Set-Location C:\Atari8Setup
~~~


ASM:

~~~powershell
git clone --branch ASM --single-branch https://github.com/Pawel-Zaczek/Atari8-AI-DevEnv.git Atari8-AI-ASM
cd Atari8-AI-ASM
~~~

Pascal:

~~~powershell
git clone --branch Pascal --single-branch https://github.com/Pawel-Zaczek/Atari8-AI-DevEnv.git Atari8-AI-Pascal
cd Atari8-AI-Pascal
~~~

BASIC:

~~~powershell
git clone --branch Basic --single-branch https://github.com/Pawel-Zaczek/Atari8-AI-DevEnv.git Atari8-AI-Basic
cd Atari8-AI-Basic
~~~

Jeśli nie masz Git, wybierz na GitHub właściwą gałąź, użyj Code -> Download ZIP, rozpakuj archiwum i otwórz PowerShell w rozpakowanym katalogu.

### 3. Uruchom instalator

ASM:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-asm.ps1
~~~

Pascal:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-pascal.ps1
~~~

BASIC wymaga legalnie posiadanego ROM Atari BASIC o rozmiarze dokładnie 8192 bajtów:

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-basic.ps1 -BasicRom C:\ROMs\ATARIBAS.ROM
~~~

### 4. Poczekaj na automatyczną walidację

Instalator sprawdza lub instaluje wymagane narzędzia, pobiera właściwy toolchain, AltirraBridge i skills, tworzy Python venv, instaluje Codex CLI oraz rozszerzenie Codex do VS Code, sprawdza wersję VS Code dla wbudowanego Copilota, tworzy starter projektu i uruchamia checker.

Poprawna instalacja kończy się wynikiem PASS.

### 5. Zaloguj Codex

~~~powershell
codex
~~~

Przy pierwszym uruchomieniu wykonaj jednorazowe logowanie do ChatGPT.

Diagnostyka:

~~~powershell
codex --version
codex doctor
~~~

### 6. Zaloguj GitHub Copilot

Otwórz VS Code, wybierz ikonę Accounts i zaloguj się do GitHub. GitHub Copilot Chat/Agent jest wbudowany w VS Code 1.116+. Instalator sprawdza wersję VS Code, a autoryzacja konta GitHub jest interaktywna.

### 7. Otwórz utworzony projekt

ASM:

~~~powershell
cd C:\Atari8Dev\projects\atari8-ai-asm
code .
~~~

Pascal:

~~~powershell
cd C:\Atari8Dev\projects\atari8-ai-pascal
code .
~~~

BASIC:

~~~powershell
cd C:\Atari8Dev\projects\atari8-ai-basic
code .
~~~

### 8. Uruchom zadania w VS Code

`Ctrl+Shift+B` uruchamia domyślne zadanie budowania lub walidacji. Pozostałe są dostępne przez `Terminal > Run Task`:

| Moduł | Zadania |
|---|---|
| ASM | `ASM: Build`, `ASM: Run`, `ASM: Smoke` |
| Pascal | `Pascal: Build`, `Pascal: Run`, `Pascal: Smoke` |
| Basic | `BASIC: Validate`, `BASIC: Run in Altirra`, `BASIC: Test Bridge` |

Zadania Run najpierw wykonują build lub walidację. Zadania Bridge wymagają zainstalowanego AltirraBridgeServer; `BASIC: Run in Altirra` wymaga jednorazowego wskazania własnego ROM Atari BASIC w GUI emulatora. Szczegóły znajdują się w README wybranej gałęzi.

## Wspólna struktura katalogów

~~~text
C:\Atari8Dev\
├── tools\
├── skills\
│   └── atari-800-skills\
├── runtime\
│   └── python\atari8-ai\
├── roms\
└── projects\
~~~

## Integracja AI

Startery korzystają z AGENTS.md, .github\copilot-instructions.md, .agents\skills\ i .claude\skills\.

## AltirraBridge

Scenariusze z ilmenit/atari-800-skills/scripts/emulator_smoke.py zostały przeniesione na Python SDK AltirraBridge. Szczegóły znajdują się w docs/ARCHITECTURE.md i docs/ALTIRRABRIDGE_PORT.md.

## Ponowna instalacja

Parametr `-Force` usuwa i odtwarza katalog startera danego modułu pod `C:\Atari8Dev\projects`. Zapisz własne zmiany z tego katalogu przed użyciem. Polecenie uruchom z katalogu pobranej gałęzi, nie z projektu startera. Przykład ASM:

~~~powershell
Set-Location C:\Atari8Setup\Atari8-AI-ASM
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-atari8-ai-asm.ps1 -Force
~~~

Szczegółowe instrukcje znajdują się w README odpowiedniej gałęzi.
