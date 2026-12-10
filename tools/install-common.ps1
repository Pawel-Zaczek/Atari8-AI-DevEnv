Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

function Refresh-Path {
    $machine=[Environment]::GetEnvironmentVariable("Path","Machine")
    $user=[Environment]::GetEnvironmentVariable("Path","User")
    $env:Path="$machine;$user"
}
function Command-Path([string[]]$Names) {
    foreach($n in $Names){$c=Get-Command $n -ErrorAction SilentlyContinue|Select-Object -First 1;if($c){return $c.Source}}
    return $null
}
function Ensure-WingetTool([string]$Friendly,[string[]]$Commands,[string[]]$Packages) {
    $found=Command-Path $Commands
    if($found){return $found}
    $winget=Command-Path @("winget.exe","winget")
    if (-not $winget) { throw "Brak $Friendly i winget."}
    foreach($pkg in $Packages){
        & $winget install --id $pkg -e --accept-package-agreements --accept-source-agreements --silent --disable-interactivity
        Refresh-Path
        $found=Command-Path $Commands
        if($found){return $found}
    }
    throw "Nie udalo sie zainstalowac $Friendly."
}
function Find-One([string]$Base,[string[]]$Names) {
    foreach($name in $Names){
        $f=Get-ChildItem -LiteralPath $Base -Recurse -File -Filter $name -ErrorAction SilentlyContinue|Select-Object -First 1
        if($f){return $f.FullName}
    }
    return $null
}
function Expand-ZipClean([string]$Zip,[string]$Destination,[string]$Downloads) {
    $tmp=Join-Path $Downloads ("extract-"+[guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $tmp|Out-Null
    try {
        Expand-Archive -LiteralPath $Zip -DestinationPath $tmp -Force
        $entries=@(Get-ChildItem -LiteralPath $tmp)
        $source=$tmp
        if($entries.Count -eq 1 -and $entries[0].PSIsContainer){$source=$entries[0].FullName}
        if(Test-Path -LiteralPath $Destination) { Remove-Item -LiteralPath $Destination -Recurse -Force}
        New-Item -ItemType Directory -Force -Path $Destination|Out-Null
        Copy-Item -Path (Join-Path $source "*") -Destination $Destination -Recurse -Force
    } finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
function Install-LatestRepoZip([string]$OwnerRepo,[string]$Destination,[string]$Downloads,[hashtable]$Headers,[switch]$Force) {
    if ((Test-Path -LiteralPath $Destination) -and -not $Force) { return }
    $release=Invoke-RestMethod -Headers $Headers -Uri "https://api.github.com/repos/$OwnerRepo/releases/latest"
    $zip=Join-Path $Downloads (($OwnerRepo-replace'/','-')+".zip")
    Invoke-WebRequest -Headers $Headers -Uri $release.zipball_url -OutFile $zip
    Expand-ZipClean $zip $Destination $Downloads
    Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
}
function Install-ReleaseAsset([string]$Tag,[string]$Regex,[string]$Destination,[string]$Downloads,[hashtable]$Headers,[switch]$Force) {
    if ((Test-Path -LiteralPath $Destination) -and -not $Force) { return }
    $release=Invoke-RestMethod -Headers $Headers -Uri "https://api.github.com/repos/ilmenit/AltirraSDL/releases/tags/$Tag"
    $asset=$release.assets|Where-Object{$_.name-match$Regex}|Select-Object -First 1
    if (-not $asset) { throw "Brak assetu $Regex w release $Tag."}
    $zip=Join-Path $Downloads $asset.name
    Invoke-WebRequest -Headers $Headers -Uri $asset.browser_download_url -OutFile $zip
    Expand-ZipClean $zip $Destination $Downloads
    Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
}
function Sync-SkillsRepo([string]$Git,[string]$SkillsRoot) {
    if(Test-Path (Join-Path $SkillsRoot ".git")){
        & $Git -C $SkillsRoot fetch --depth 1 origin main
        if($LASTEXITCODE -ne 0) { throw "git fetch atari-800-skills failed"}
        & $Git -C $SkillsRoot reset --hard origin/main
        if($LASTEXITCODE -ne 0) { throw "git reset atari-800-skills failed"}
    } else {
        if(Test-Path $SkillsRoot) { Remove-Item $SkillsRoot -Recurse -Force}
        & $Git clone --depth 1 https://github.com/ilmenit/atari-800-skills.git $SkillsRoot
        if($LASTEXITCODE -ne 0) { throw "git clone atari-800-skills failed"}
    }
}
function New-SkillJunction([string]$Link,[string]$Target) {
    if(Test-Path -LiteralPath $Link) { Remove-Item -LiteralPath $Link -Recurse -Force}
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Link)|Out-Null
    New-Item -ItemType Junction -Path $Link -Target $Target|Out-Null
}
function Install-AISkills([string]$Project,[string]$SkillsRoot,[string]$VenvPython,[bool]$IncludeMads) {
    foreach($baseName in @(".agents\skills",".claude\skills")){
        $base=Join-Path $Project $baseName
        New-Item -ItemType Directory -Force -Path $base|Out-Null
        New-SkillJunction (Join-Path $base "atari8bit") $SkillsRoot
        if($IncludeMads){New-SkillJunction (Join-Path $base "mads") (Join-Path $SkillsRoot "mads")}
        & $VenvPython -m altirra_bridge.install_skills --dest $base --force
        if($LASTEXITCODE -ne 0) { throw "Instalacja skillu altirra-bridge nie powiodla sie."}
    }
}
function Install-BridgePython([string]$Py,[string]$BridgeRoot,[string]$Venv,[string]$SkillsRoot) {
    if (-not (Test-Path (Join-Path $Venv "Scripts\python.exe"))){& $Py -3 -m venv $Venv;if($LASTEXITCODE -ne 0) { throw "venv failed"}}
    $vp=Join-Path $Venv "Scripts\python.exe"
    & $vp -m pip install --upgrade pip
    $sdk=Get-ChildItem -LiteralPath $BridgeRoot -Recurse -Directory -ErrorAction Stop|Where-Object{$_.FullName-match'[\\/]sdk[\\/]python}|Select-Object -First 1
    if (-not $sdk) { throw "Nie znaleziono AltirraBridge sdk/python."}
    & $vp -m pip install $sdk.FullName
    if($LASTEXITCODE -ne 0) { throw "pip install altirra_bridge failed"}
    $req=Join-Path $SkillsRoot "tests\requirements.txt"
    if(Test-Path $req){& $vp -m pip install -r $req;if($LASTEXITCODE -ne 0) { throw "pip install skills requirements failed"}}
    return $vp
}


function Update-VSCodeNonInteractive {
    $winget=Command-Path @("winget.exe","winget")
    if (-not $winget) { return }
    Write-Host "Sprawdzanie aktualizacji VS Code..." -ForegroundColor Cyan
    & $winget upgrade --id Microsoft.VisualStudioCode -e --accept-package-agreements --accept-source-agreements --silent --disable-interactivity | Out-Host
    # Winget returns a non-zero code also when there is no applicable update in some versions.
    Refresh-Path
}

function Install-VSCodeExtension([string]$Code,[string]$ExtensionId,[bool]$Required=$true) {
    $installed=@(& $Code --list-extensions)
    if($installed | Where-Object { $_.Trim().ToLowerInvariant() -eq $ExtensionId.ToLowerInvariant() }) {
        Write-Host "VS Code extension already installed: $ExtensionId" -ForegroundColor DarkGray
        return $true
    }

    Write-Host "Installing VS Code extension: $ExtensionId"
    & $Code --install-extension $ExtensionId --force | Out-Host
    $exitCode=$LASTEXITCODE

    $installed=@(& $Code --list-extensions)
    $present=[bool]($installed | Where-Object { $_.Trim().ToLowerInvariant() -eq $ExtensionId.ToLowerInvariant() })
    if($present) { return $true }

    if($Required) {
        throw ("Nie udalo sie zainstalowac wymaganego rozszerzenia VS Code: {0} (exit {1})" -f $ExtensionId,$exitCode)
    }

    Write-Warning ("Nie udalo sie zainstalowac opcjonalnego rozszerzenia VS Code: {0}. Agent Mode pozostaje dostepny przez GitHub Copilot Chat." -f $ExtensionId)
    return $false
}

function Install-AIDeveloperTools([string]$Code) {
    Write-Host "Instalacja/aktualizacja narzedzi AI..." -ForegroundColor Cyan

    $env:GIT_TERMINAL_PROMPT="0"
    $env:NPM_CONFIG_FUND="false"
    $env:NPM_CONFIG_AUDIT="false"
    $env:NPM_CONFIG_UPDATE_NOTIFIER="false"

    Update-VSCodeNonInteractive
    $Code = Command-Path @("code.cmd","code.exe","code")
    if (-not $Code) { throw "Nie znaleziono CLI VS Code po aktualizacji." }

    Write-Host "VS Code:" -ForegroundColor DarkGray
    & $Code --version | Select-Object -First 1 | Out-Host

    $node = Command-Path @("node.exe","node")
    $npm = Command-Path @("npm.cmd","npm.exe","npm")
    if (-not $node -or -not $npm) {
        $node = Ensure-WingetTool "Node.js LTS" @("node.exe","node") @("OpenJS.NodeJS.LTS")
        Refresh-Path
        $npm = Command-Path @("npm.cmd","npm.exe","npm")
    }
    if (-not $npm) { throw "Nie znaleziono npm po instalacji Node.js." }

    & $npm install -g "@openai/codex@latest" --no-audit --no-fund | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "Instalacja Codex CLI nie powiodla sie." }
    Refresh-Path

    $codex = Command-Path @("codex.cmd","codex.exe","codex")
    if (-not $codex) { throw "Codex CLI zainstalowany, ale polecenie codex nie jest widoczne w PATH." }
    & $codex --version | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "codex --version nie powiodlo sie." }

    # Codex VS Code integration.
    Install-VSCodeExtension $Code "openai.chatgpt" $true | Out-Null

    # Current Copilot Agent/Chat surface. This is the required Copilot component.
    Install-VSCodeExtension $Code "GitHub.copilot-chat" $true | Out-Null

    # Separate inline-completions extension. Keep optional because VS Code/Copilot
    # packaging can vary between releases; failure must not abort Agent Mode setup.
    Install-VSCodeExtension $Code "GitHub.copilot" $false | Out-Null

    return $codex
}

function Test-VSCodeExtension([string]$Code,[string]$ExtensionId) {
    $items = @(& $Code --list-extensions)
    return [bool]($items | Where-Object { $_.Trim().ToLowerInvariant() -eq $ExtensionId.ToLowerInvariant() })
}

function Invoke-CodexDoctorNonFatal([string]$Codex) {
    Write-Host ""
    Write-Host "Codex Doctor (diagnostyka; logowanie moze wymagac interakcji):" -ForegroundColor Cyan
    & $Codex doctor | Out-Host
    $code = $LASTEXITCODE
    if ($code -ne 0) {
        Write-Warning "codex doctor zakonczyl sie kodem $code. Instalacja CLI jest poprawna, ale moze byc wymagane logowanie lub konfiguracja sieci."
    }
    return $code
}
}|Select-Object -First 1
    if (-not $sdk) { throw "Nie znaleziono AltirraBridge sdk/python."}
    & $vp -m pip install $sdk.FullName
    if($LASTEXITCODE -ne 0) { throw "pip install altirra_bridge failed"}
    $req=Join-Path $SkillsRoot "tests\requirements.txt"
    if(Test-Path $req){& $vp -m pip install -r $req;if($LASTEXITCODE -ne 0) { throw "pip install skills requirements failed"}}
    return $vp
}


function Update-VSCodeNonInteractive {
    $winget=Command-Path @("winget.exe","winget")
    if (-not $winget) { return }
    Write-Host "Sprawdzanie aktualizacji VS Code..." -ForegroundColor Cyan
    & $winget upgrade --id Microsoft.VisualStudioCode -e --accept-package-agreements --accept-source-agreements --silent --disable-interactivity | Out-Host
    # Winget returns a non-zero code also when there is no applicable update in some versions.
    Refresh-Path
}

function Install-VSCodeExtension([string]$Code,[string]$ExtensionId,[bool]$Required=$true) {
    $installed=@(& $Code --list-extensions)
    if($installed | Where-Object { $_.Trim().ToLowerInvariant() -eq $ExtensionId.ToLowerInvariant() }) {
        Write-Host "VS Code extension already installed: $ExtensionId" -ForegroundColor DarkGray
        return $true
    }

    Write-Host "Installing VS Code extension: $ExtensionId"
    & $Code --install-extension $ExtensionId --force | Out-Host
    $exitCode=$LASTEXITCODE

    $installed=@(& $Code --list-extensions)
    $present=[bool]($installed | Where-Object { $_.Trim().ToLowerInvariant() -eq $ExtensionId.ToLowerInvariant() })
    if($present) { return $true }

    if($Required) {
        throw ("Nie udalo sie zainstalowac wymaganego rozszerzenia VS Code: {0} (exit {1})" -f $ExtensionId,$exitCode)
    }

    Write-Warning ("Nie udalo sie zainstalowac opcjonalnego rozszerzenia VS Code: {0}. Agent Mode pozostaje dostepny przez GitHub Copilot Chat." -f $ExtensionId)
    return $false
}

function Install-AIDeveloperTools([string]$Code) {
    Write-Host "Instalacja/aktualizacja narzedzi AI..." -ForegroundColor Cyan

    $env:GIT_TERMINAL_PROMPT="0"
    $env:NPM_CONFIG_FUND="false"
    $env:NPM_CONFIG_AUDIT="false"
    $env:NPM_CONFIG_UPDATE_NOTIFIER="false"

    Update-VSCodeNonInteractive
    $Code = Command-Path @("code.cmd","code.exe","code")
    if (-not $Code) { throw "Nie znaleziono CLI VS Code po aktualizacji." }

    Write-Host "VS Code:" -ForegroundColor DarkGray
    & $Code --version | Select-Object -First 1 | Out-Host

    $node = Command-Path @("node.exe","node")
    $npm = Command-Path @("npm.cmd","npm.exe","npm")
    if (-not $node -or -not $npm) {
        $node = Ensure-WingetTool "Node.js LTS" @("node.exe","node") @("OpenJS.NodeJS.LTS")
        Refresh-Path
        $npm = Command-Path @("npm.cmd","npm.exe","npm")
    }
    if (-not $npm) { throw "Nie znaleziono npm po instalacji Node.js." }

    & $npm install -g "@openai/codex@latest" --no-audit --no-fund | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "Instalacja Codex CLI nie powiodla sie." }
    Refresh-Path

    $codex = Command-Path @("codex.cmd","codex.exe","codex")
    if (-not $codex) { throw "Codex CLI zainstalowany, ale polecenie codex nie jest widoczne w PATH." }
    & $codex --version | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "codex --version nie powiodlo sie." }

    # Codex VS Code integration.
    Install-VSCodeExtension $Code "openai.chatgpt" $true | Out-Null

    # Current Copilot Agent/Chat surface. This is the required Copilot component.
    Install-VSCodeExtension $Code "GitHub.copilot-chat" $true | Out-Null

    # Separate inline-completions extension. Keep optional because VS Code/Copilot
    # packaging can vary between releases; failure must not abort Agent Mode setup.
    Install-VSCodeExtension $Code "GitHub.copilot" $false | Out-Null

    return $codex
}

function Test-VSCodeExtension([string]$Code,[string]$ExtensionId) {
    $items = @(& $Code --list-extensions)
    return [bool]($items | Where-Object { $_.Trim().ToLowerInvariant() -eq $ExtensionId.ToLowerInvariant() })
}

function Invoke-CodexDoctorNonFatal([string]$Codex) {
    Write-Host ""
    Write-Host "Codex Doctor (diagnostyka; logowanie moze wymagac interakcji):" -ForegroundColor Cyan
    & $Codex doctor | Out-Host
    $code = $LASTEXITCODE
    if ($code -ne 0) {
        Write-Warning "codex doctor zakonczyl sie kodem $code. Instalacja CLI jest poprawna, ale moze byc wymagane logowanie lub konfiguracja sieci."
    }
    return $code
}
