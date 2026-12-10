[CmdletBinding()]param([string]$Root="C:\Atari8Dev",[string]$XLROM="")
$ErrorActionPreference="Stop";$ok=$true
function C([string]$n,[bool]$v,[string]$d){$s=if($v){"PASS"}else{"FAIL"};Write-Host ("{0,-32} {1,-5} {2}"-f $n,$s,$d);if (-not $v){$script:ok=$false}}
$p=Join-Path $Root "projects\atari8-ai-asm";$skills=Join-Path $Root "skills\atari-800-skills";$vp=Join-Path $Root "runtime\python\atari8-ai\Scripts\python.exe"
$mads=Get-ChildItem (Join-Path $Root "tools\MADS") -Recurse -Filter mads.exe -ErrorAction SilentlyContinue|Select-Object -First 1
$bridge=Get-ChildItem (Join-Path $Root "tools\AltirraBridge") -Recurse -Filter AltirraBridgeServer.exe -ErrorAction SilentlyContinue|Select-Object -First 1
C "MADS" ([bool]$mads) $(if($mads){$mads.FullName}else{"brak"});C "AltirraBridgeServer" ([bool]$bridge) $(if($bridge){$bridge.FullName}else{"brak"})
C "atari8bit skill" (Test-Path (Join-Path $p ".agents\skills\atari8bit\SKILL.md")) "project skill"
C "mads skill" (Test-Path (Join-Path $p ".agents\skills\mads\SKILL.md")) "project skill"
C "altirra-bridge skill" (Test-Path (Join-Path $p ".agents\skills\altirra-bridge\SKILL.md")) "project skill"
C "Python venv" (Test-Path $vp) $vp
if(Test-Path $vp){& $vp -c "import altirra_bridge, py65; print('imports OK')";C "Python packages" ($LASTEXITCODE -eq 0) "altirra_bridge + py65"}
if ((Test-Path $vp) -and (Test-Path $p)){
  Push-Location $p
  try{
    & $vp tools\build.py;C "Starter build" (($LASTEXITCODE -eq 0) -and (Test-Path "build\main.xex")) "build\\main.xex"
    if($bridge){& $vp tests\test_project_smoke.py --bridge-exe $bridge.FullName --xex build\main.xex;C "Starter Bridge smoke" ($LASTEXITCODE -eq 0) "RAM marker $0600=$2A"}
    if($bridge){$a=@("tests\altirra_bridge_smoke.py","--bridge-exe",$bridge.FullName,"--skills-root",$skills,"--mads",$mads.FullName);if($XLROM){$a+=@("--rom",$XLROM)};& $vp @a;C "Ported upstream smoke matrix" ($LASTEXITCODE -eq 0) "PAL + NTSC"}
  }finally{Pop-Location}
}
if($ok){Write-Host "WYNIK: PASS" -ForegroundColor Green;exit 0}else{Write-Host "WYNIK: FAIL" -ForegroundColor Red;exit 1}
