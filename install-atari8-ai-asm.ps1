#requires -Version 5.1
[CmdletBinding()]
param([string]$Root="C:\Atari8Dev",[string]$XLROM="",[switch]$Force,[switch]$OpenVSCode)
. "$PSScriptRoot\tools\install-common.ps1"

$Headers=@{"User-Agent"="Atari8-AI-DevEnv";"Accept"="application/vnd.github+json"}
$Tools=Join-Path $Root "tools"; $Runtime=Join-Path $Root "runtime"; $Downloads=Join-Path $Runtime "downloads"
$Projects=Join-Path $Root "projects"; $Project=Join-Path $Projects "atari8-ai-asm"
$SkillsRoot=Join-Path $Root "skills\atari-800-skills"; $Venv=Join-Path $Runtime "python\atari8-ai"
New-Item -ItemType Directory -Force -Path $Tools,$Runtime,$Downloads,$Projects,(Split-Path $SkillsRoot -Parent)|Out-Null
$git=Ensure-WingetTool "Git" @("git.exe","git") @("Git.Git")
$py=Ensure-WingetTool "Python" @("py.exe","py") @("Python.Python.3.13","Python.Python.3.12")
$code=Ensure-WingetTool "VS Code" @("code.cmd","code.exe","code") @("Microsoft.VisualStudioCode")
$codex=Install-AIDeveloperTools $code
Install-LatestRepoZip "tebe6502/Mad-Assembler" (Join-Path $Tools "MADS") $Downloads $Headers -Force:$Force
Install-ReleaseAsset "nightly-bridge" "AltirraBridge-.*-windows-x86_64\.zip$" (Join-Path $Tools "AltirraBridge") $Downloads $Headers -Force:$Force
Install-ReleaseAsset "nightly" "AltirraSDL-.*windows-x86_64\.zip$" (Join-Path $Tools "AltirraSDL") $Downloads $Headers -Force:$Force
Sync-SkillsRepo $git $SkillsRoot
$mads=Find-One (Join-Path $Tools "MADS") @("mads.exe")
$bridge=Find-One (Join-Path $Tools "AltirraBridge") @("AltirraBridgeServer.exe")
$gui=Find-One (Join-Path $Tools "AltirraSDL") @("AltirraSDL.exe","Altirra64.exe","Altirra.exe")
if (-not $mads -or -not $bridge -or -not $gui) { throw "Niekompletna instalacja MADS/Altirra."}
$vp=Install-BridgePython $py (Join-Path $Tools "AltirraBridge") $Venv $SkillsRoot
[Environment]::SetEnvironmentVariable("MADS",$mads,"User");$env:MADS=$mads
[Environment]::SetEnvironmentVariable("ALTIRRA_BRIDGE_EXE",$bridge,"User");$env:ALTIRRA_BRIDGE_EXE=$bridge
[Environment]::SetEnvironmentVariable("ATARI_EMULATOR",$gui,"User");$env:ATARI_EMULATOR=$gui
if ((Test-Path $Project) -and $Force) { Remove-Item $Project -Recurse -Force}
if (-not (Test-Path $Project)){New-Item -ItemType Directory -Force -Path $Project|Out-Null;Copy-Item (Join-Path $PSScriptRoot "template\atari8-ai-asm\*") $Project -Recurse -Force}
Install-AISkills $Project $SkillsRoot $vp $true
$args=@("-Root",$Root)
if($XLROM){$args+=@("-XLROM",$XLROM)}
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "check-atari8-ai-asm.ps1") @args
if($LASTEXITCODE -ne 0){exit 1}
Write-Host "INSTALACJA ASM AI: PASS" -ForegroundColor Green
Write-Host "Upstream atari-800-skills regression jest osobno walidowany w CI na przypietym przez upstream MADS." -ForegroundColor DarkGray
Invoke-CodexDoctorNonFatal $codex | Out-Null
Write-Host "Jesli Codex nie jest zalogowany, uruchom w nowym terminalu: codex" -ForegroundColor Yellow
Write-Host "Jesli Copilot nie jest zalogowany, uzyj ikony Accounts w VS Code i zaloguj sie do GitHub." -ForegroundColor Yellow
if($OpenVSCode){& $code $Project}
