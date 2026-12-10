#requires -Version 5.1
[CmdletBinding()]param([string]$Root="C:\Atari8Dev",[switch]$Force,[switch]$OpenVSCode)
. "$PSScriptRoot\tools\install-common.ps1"
$Headers=@{"User-Agent"="Atari8-AI-DevEnv";"Accept"="application/vnd.github+json"};$Tools=Join-Path $Root "tools";$Runtime=Join-Path $Root "runtime";$Downloads=Join-Path $Runtime "downloads";$Project=Join-Path $Root "projects\atari8-ai-pascal";$SkillsRoot=Join-Path $Root "skills\atari-800-skills";$Venv=Join-Path $Runtime "python\atari8-ai"
New-Item -ItemType Directory -Force -Path $Tools,$Runtime,$Downloads,(Join-Path $Root "projects"),(Split-Path $SkillsRoot -Parent)|Out-Null
$git=Ensure-WingetTool "Git" @("git.exe","git") @("Git.Git");$py=Ensure-WingetTool "Python" @("py.exe","py") @("Python.Python.3.13","Python.Python.3.12");$code=Ensure-WingetTool "VS Code" @("code.cmd","code") @("Microsoft.VisualStudioCode");$codex=Install-AIDeveloperTools $code
Install-LatestRepoZip "tebe6502/Mad-Assembler" (Join-Path $Tools "MADS") $Downloads $Headers -Force:$Force;Install-LatestRepoZip "tebe6502/Mad-Pascal" (Join-Path $Tools "Mad-Pascal") $Downloads $Headers -Force:$Force;Install-ReleaseAsset "nightly-bridge" "AltirraBridge-.*-windows-x86_64\.zip$" (Join-Path $Tools "AltirraBridge") $Downloads $Headers -Force:$Force;Install-ReleaseAsset "nightly" "AltirraSDL-.*windows-x86_64\.zip$" (Join-Path $Tools "AltirraSDL") $Downloads $Headers -Force:$Force
Sync-SkillsRepo $git $SkillsRoot;$mads=Find-One (Join-Path $Tools "MADS") @("mads.exe");$mp=Find-One (Join-Path $Tools "Mad-Pascal") @("mp.exe");$bridge=Find-One (Join-Path $Tools "AltirraBridge") @("AltirraBridgeServer.exe");$gui=Find-One (Join-Path $Tools "AltirraSDL") @("AltirraSDL.exe")
if (-not $mads -or -not $mp -or -not $bridge) { throw "Niekompletne narzedzia."};$vp=Install-BridgePython $py (Join-Path $Tools "AltirraBridge") $Venv $SkillsRoot
$env:MADS=$mads;$env:MAD_PASCAL=$mp;$env:MAD_PASCAL_ROOT=Join-Path $Tools "Mad-Pascal";$env:ALTIRRA_BRIDGE_EXE=$bridge;$env:ATARI_EMULATOR=$gui
if ((Test-Path $Project) -and $Force) { Remove-Item $Project -Recurse -Force};if (-not (Test-Path $Project)){New-Item -ItemType Directory -Force -Path $Project|Out-Null;Copy-Item (Join-Path $PSScriptRoot "template\atari8-ai-pascal\*") $Project -Recurse -Force}
Install-AISkills $Project $SkillsRoot $vp $false
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "check-atari8-ai-pascal.ps1") -Root $Root
if($LASTEXITCODE -ne 0){exit 1};Write-Host "INSTALACJA PASCAL AI: PASS" -ForegroundColor Green;Write-Host "Po instalacji uruchom recznie: codex  (logowanie) oraz opcjonalnie: codex doctor" -ForegroundColor Yellow;Write-Host "Jesli Copilot nie jest zalogowany, zaloguj GitHub w VS Code." -ForegroundColor Yellow;if($OpenVSCode){& $code $Project}
