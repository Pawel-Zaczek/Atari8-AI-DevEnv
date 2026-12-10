[CmdletBinding()]param([string]$Root="C:\Atari8Dev")
. "$PSScriptRoot\tools\install-common.ps1"
$ErrorActionPreference="Stop";$ok=$true
function C([string]$n,[bool]$v,[string]$d){$s=if($v){"PASS"}else{"FAIL"};Write-Host ("{0,-32} {1,-5} {2}"-f $n,$s,$d);if(-not $v){$script:ok=$false}}
$p=Join-Path $Root "projects\atari8-ai-basic"
$vp=Join-Path $Root "runtime\python\atari8-ai\Scripts\python.exe"
$bridge=Get-ChildItem (Join-Path $Root "tools\AltirraBridge") -Recurse -Filter AltirraBridgeServer.exe -ErrorAction SilentlyContinue|Select-Object -First 1
$rom=Join-Path $Root "roms\ATARIBAS.ROM"
C "Project" (Test-Path $p) $p
C "Python venv" (Test-Path $vp) $vp
C "AltirraBridgeServer" ([bool]$bridge) $(if($bridge){$bridge.FullName}else{"brak"})
C "Atari BASIC ROM" ((Test-Path $rom) -and ((Get-Item $rom).Length -eq 8192)) $rom
C "AGENTS.md" (Test-Path (Join-Path $p "AGENTS.md")) "project instructions"
C "Copilot instructions" (Test-Path (Join-Path $p ".github\copilot-instructions.md")) ".github/copilot-instructions.md"
C "atari8bit skill" (Test-Path (Join-Path $p ".agents\skills\atari8bit\SKILL.md")) "project skill"
C "altirra-bridge skill" (Test-Path (Join-Path $p ".agents\skills\altirra-bridge\SKILL.md")) "project skill"
$code=Get-Command code -ErrorAction SilentlyContinue
$codex=Get-Command codex -ErrorAction SilentlyContinue
C "Codex CLI" ([bool]$codex) $(if($codex){(& $codex.Source --version 2>&1|Select-Object -First 1).ToString()}else{"brak"})
if($code){
  C "VS Code Codex extension" (Test-VSCodeExtension $code.Source "openai.chatgpt") "openai.chatgpt"
  $copilotBase=Test-VSCodeExtension $code.Source "GitHub.copilot"
  $copilotChat=Test-VSCodeExtension $code.Source "GitHub.copilot-chat"
  C "GitHub Copilot Chat/Agent" $copilotChat "GitHub.copilot-chat"
  $baseStatus=if($copilotBase){"installed"}else{"optional/not installed"}
  Write-Host ("{0,-32} {1,-5} {2}"-f "GitHub Copilot inline","INFO",$baseStatus)
}else{C "VS Code" $false "brak"}
if((Test-Path $vp)-and(Test-Path $p)){
  Push-Location $p
  try{
    & $vp tools\validate_basic.py src\main.bas
    C "BASIC source validation" ($LASTEXITCODE -eq 0) "src\\main.bas"
    if($bridge){& $vp tests\test_basic_bridge.py --bridge-exe $bridge.FullName --basic-rom $rom --source src\main.bas;C "Original BASIC Bridge smoke" ($LASTEXITCODE -eq 0) "RAM marker"}
  }finally{Pop-Location}
}
if($ok){Write-Host "WYNIK: PASS" -ForegroundColor Green;exit 0}else{Write-Host "WYNIK: FAIL" -ForegroundColor Red;exit 1}
