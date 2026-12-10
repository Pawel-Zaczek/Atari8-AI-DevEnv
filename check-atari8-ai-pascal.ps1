[CmdletBinding()]param([string]$Root="C:\Atari8Dev")
$ErrorActionPreference="Stop";$p=Join-Path $Root "projects\atari8-ai-pascal";$vp=Join-Path $Root "runtime\python\atari8-ai\Scripts\python.exe";$bridge=Get-ChildItem (Join-Path $Root "tools\AltirraBridge") -Recurse -Filter AltirraBridgeServer.exe|Select-Object -First 1
Push-Location $p
try{& $vp tools\build_pascal.py;if($LASTEXITCODE -ne 0){exit 1};& $vp tests\test_pascal_bridge.py --bridge-exe $bridge.FullName --xex build\main.xex;if($LASTEXITCODE -ne 0){exit 1};if (-not (Test-Path ".agents\skills\atari8bit\SKILL.md")){exit 1};if (-not (Test-Path ".agents\skills\altirra-bridge\SKILL.md")){exit 1};Write-Host "WYNIK: PASS" -ForegroundColor Green}finally{Pop-Location}
