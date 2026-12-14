#requires -Version 5.1
[CmdletBinding()]param([string]$Root="C:\Atari8Dev",[Parameter(Mandatory=$true)][string]$BasicRom,[switch]$Force,[switch]$OpenVSCode)
. "$PSScriptRoot\tools\install-common.ps1"
$src=(Resolve-Path -LiteralPath $BasicRom -ErrorAction Stop).Path
if ((Get-Item -LiteralPath $src).Length -ne 8192) { throw "Atari BASIC ROM musi miec 8192 bajtow." }
$Headers=@{"User-Agent"="Atari8-AI-DevEnv";"Accept"="application/vnd.github+json"};$Tools=Join-Path $Root "tools";$Runtime=Join-Path $Root "runtime";$Downloads=Join-Path $Runtime "downloads";$Project=Join-Path $Root "projects\atari8-ai-basic";$SkillsRoot=Join-Path $Root "skills\atari-800-skills";$Venv=Join-Path $Runtime "python\atari8-ai";$Roms=Join-Path $Root "roms"
New-Item -ItemType Directory -Force -Path $Tools,$Runtime,$Downloads,(Join-Path $Root "projects"),(Split-Path $SkillsRoot -Parent),$Roms|Out-Null
$git=Ensure-WingetTool "Git" @("git.exe","git") @("Git.Git");$py=Ensure-Python;$code=Ensure-WingetTool "VS Code" @("code.cmd","code") @("Microsoft.VisualStudioCode");$codex=Install-AIDeveloperTools $code
Install-ReleaseAsset "nightly-bridge" "AltirraBridge-.*-windows-x86_64\.zip$" (Join-Path $Tools "AltirraBridge") $Downloads $Headers -Force:$Force;Install-ReleaseAsset "nightly" "AltirraSDL-.*windows-x86_64\.zip$" (Join-Path $Tools "AltirraSDL") $Downloads $Headers -Force:$Force;Sync-SkillsRepo $git $SkillsRoot
$bridge=Find-One (Join-Path $Tools "AltirraBridge") @("AltirraBridgeServer.exe");$gui=Find-One (Join-Path $Tools "AltirraSDL") @("AltirraSDL.exe","Altirra64.exe","Altirra.exe");if (-not $bridge -or -not $gui) { throw "Niekompletna instalacja AltirraBridge/AltirraSDL." };$vp=Install-BridgePython $py (Join-Path $Tools "AltirraBridge") $Venv $SkillsRoot
$rom=Join-Path $Roms "ATARIBAS.ROM";if ($src -ne $rom) { Copy-Item -LiteralPath $src -Destination $rom -Force }
$env:ALTIRRA_BRIDGE_EXE=$bridge;$env:ATARI_EMULATOR=$gui;$env:ATARI_BASIC_ROM=$rom
if ((Test-Path $Project) -and $Force) { Remove-Item $Project -Recurse -Force};if (-not (Test-Path $Project)){New-Item -ItemType Directory -Force -Path $Project|Out-Null;Copy-Item (Join-Path $PSScriptRoot "template\atari8-ai-basic\*") $Project -Recurse -Force}
Install-AISkills $Project $SkillsRoot $vp $false (Join-Path $Tools "AltirraBridge")
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "check-atari8-ai-basic.ps1") -Root $Root
if($LASTEXITCODE -ne 0){exit 1};Write-Host "INSTALACJA BASIC AI: PASS" -ForegroundColor Green;Write-Host "Po instalacji uruchom recznie: codex  (logowanie) oraz opcjonalnie: codex doctor" -ForegroundColor Yellow;Write-Host "GitHub Copilot jest wbudowany w VS Code. Zaloguj GitHub przez ikonę Accounts w VS Code." -ForegroundColor Yellow;if($OpenVSCode){& $code $Project}
