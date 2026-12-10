[CmdletBinding()]param([string]$Root="C:\Atari8Dev")
$ErrorActionPreference="Stop";$p=Join-Path $Root "projects\atari8-ai-basic";$vp=Join-Path $Root "runtime\python\atari8-ai\Scripts\python.exe";$bridge=Get-ChildItem (Join-Path $Root "tools\AltirraBridge") -Recurse -Filter AltirraBridgeServer.exe|Select-Object -First 1;$rom=Join-Path $Root "roms\ATARIBAS.ROM"
if (-not (Test-Path $rom) -or (Get-Item $rom).Length -ne 8192) { throw "Brak poprawnego ATARIBAS.ROM"}
Push-Location $p
try{& $vp tools\validate_basic.py src\main.bas;if($LASTEXITCODE -ne 0){exit 1};& $vp tests\test_basic_bridge.py --bridge-exe $bridge.FullName --basic-rom $rom --source src\main.bas;if($LASTEXITCODE -ne 0){exit 1};if (-not (Test-Path ".agents\skills\atari8bit\SKILL.md")){exit 1};if (-not (Test-Path ".agents\skills\altirra-bridge\SKILL.md")){exit 1};Write-Host "WYNIK: PASS" -ForegroundColor Green}finally{Pop-Location}
