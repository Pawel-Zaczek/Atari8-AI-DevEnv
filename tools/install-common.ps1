Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$env:GIT_TERMINAL_PROMPT = "0"
$env:PIP_DISABLE_PIP_VERSION_CHECK = "1"

function Refresh-Path {
    $machine = [Environment]::GetEnvironmentVariable("Path","Machine")
    $user = [Environment]::GetEnvironmentVariable("Path","User")
    $current = $env:Path
    $env:Path = (@($current,$machine,$user) | Where-Object { $_ }) -join ';'
}

function Ensure-Python {
    foreach ($name in @("py.exe","py","python.exe","python")) {
        $candidate = Command-Path @($name)
        if (-not $candidate) { continue }
        try {
            if ($name -match '^py(\.exe)?$') {
                & $candidate -3 -c "import venv" 2>&1 | Out-Null
            }
            else {
                & $candidate -c "import venv" 2>&1 | Out-Null
            }
            if ($LASTEXITCODE -eq 0) { return $candidate }
        }
        catch { }
    }
    $winget = Command-Path @("winget.exe","winget")
    if (-not $winget) { throw "Brak dzialajacego Python 3 i winget." }
    foreach ($pkg in @("Python.Python.3.13","Python.Python.3.12")) {
        & $winget install --id $pkg -e --accept-package-agreements --accept-source-agreements --silent --disable-interactivity | Out-Host
        Refresh-Path
        foreach ($name in @("py.exe","py","python.exe","python")) {
            $candidate = Command-Path @($name)
            if (-not $candidate) { continue }
            try {
                if ($name -match '^py(\.exe)?$') { & $candidate -3 -c "import venv" 2>&1 | Out-Null }
                else { & $candidate -c "import venv" 2>&1 | Out-Null }
                if ($LASTEXITCODE -eq 0) { return $candidate }
            }
            catch { }
        }
    }
    throw "Nie udalo sie zainstalowac dzialajacego Python 3."
}

function Command-Path([string[]]$Names) {
    foreach ($n in $Names) {
        $c = Get-Command $n -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($c) { return $c.Source }
    }
    return $null
}

function Ensure-WingetTool([string]$Friendly,[string[]]$Commands,[string[]]$Packages) {
    $found = Command-Path $Commands
    if ($found) { return $found }

    $winget = Command-Path @("winget.exe","winget")
    if (-not $winget) { throw "Brak $Friendly i winget." }

    foreach ($pkg in $Packages) {
        & $winget install --id $pkg -e --accept-package-agreements --accept-source-agreements --silent --disable-interactivity | Out-Host
        Refresh-Path
        $found = Command-Path $Commands
        if ($found) { return $found }
    }

    throw "Nie udalo sie zainstalowac $Friendly."
}

function Find-One([string]$Base,[string[]]$Names) {
    foreach ($name in $Names) {
        $f = Get-ChildItem -LiteralPath $Base -Recurse -File -Filter $name -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($f) { return $f.FullName }
    }
    return $null
}

function Expand-ZipClean([string]$Zip,[string]$Destination,[string]$Downloads) {
    $tmp = Join-Path $Downloads ("extract-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    try {
        Expand-Archive -LiteralPath $Zip -DestinationPath $tmp -Force
        $entries = @(Get-ChildItem -LiteralPath $tmp)
        $source = $tmp
        if ($entries.Count -eq 1 -and $entries[0].PSIsContainer) {
            $source = $entries[0].FullName
        }

        if (Test-Path -LiteralPath $Destination) {
            Remove-Item -LiteralPath $Destination -Recurse -Force
        }

        New-Item -ItemType Directory -Force -Path $Destination | Out-Null
        Copy-Item -Path (Join-Path $source "*") -Destination $Destination -Recurse -Force
    }
    finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Install-LatestRepoZip(
    [string]$OwnerRepo,
    [string]$Destination,
    [string]$Downloads,
    [hashtable]$Headers,
    [switch]$Force
) {
    if ((Test-Path -LiteralPath $Destination) -and -not $Force) { return }

    $release = Invoke-RestMethod -Headers $Headers -Uri "https://api.github.com/repos/$OwnerRepo/releases/latest"
    $zip = Join-Path $Downloads (($OwnerRepo -replace '/','-') + ".zip")
    Invoke-WebRequest -Headers $Headers -Uri $release.zipball_url -OutFile $zip
    Expand-ZipClean $zip $Destination $Downloads
    Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
}

function Install-ReleaseAsset(
    [string]$Tag,
    [string]$Regex,
    [string]$Destination,
    [string]$Downloads,
    [hashtable]$Headers,
    [switch]$Force
) {
    if ((Test-Path -LiteralPath $Destination) -and -not $Force) { return }

    $release = Invoke-RestMethod -Headers $Headers -Uri "https://api.github.com/repos/ilmenit/AltirraSDL/releases/tags/$Tag"
    $asset = $release.assets | Where-Object { $_.name -match $Regex } | Select-Object -First 1
    if (-not $asset) { throw "Brak assetu $Regex w release $Tag." }

    $zip = Join-Path $Downloads $asset.name
    Invoke-WebRequest -Headers $Headers -Uri $asset.browser_download_url -OutFile $zip
    Expand-ZipClean $zip $Destination $Downloads
    Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
}

function Sync-SkillsRepo([string]$Git,[string]$SkillsRoot) {
    if (Test-Path (Join-Path $SkillsRoot ".git")) {
        & $Git -C $SkillsRoot fetch --depth 1 origin main
        if ($LASTEXITCODE -ne 0) { throw "git fetch atari-800-skills failed" }

        & $Git -C $SkillsRoot reset --hard origin/main
        if ($LASTEXITCODE -ne 0) { throw "git reset atari-800-skills failed" }
    }
    else {
        if (Test-Path $SkillsRoot) {
            Remove-Item $SkillsRoot -Recurse -Force
        }

        & $Git clone --depth 1 https://github.com/ilmenit/atari-800-skills.git $SkillsRoot
        if ($LASTEXITCODE -ne 0) { throw "git clone atari-800-skills failed" }
    }
}

function New-SkillJunction([string]$Link,[string]$Target) {
    if (Test-Path -LiteralPath $Link) {
        Remove-Item -LiteralPath $Link -Recurse -Force
    }

    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Link) | Out-Null
    New-Item -ItemType Junction -Path $Link -Target $Target | Out-Null
}

function Install-AISkills([string]$Project,[string]$SkillsRoot,[string]$VenvPython,[bool]$IncludeMads,[string]$BridgeRoot) {
    $bridgeSkill = Join-Path $BridgeRoot "skills\altirra-bridge"
    if (-not (Test-Path -LiteralPath (Join-Path $bridgeSkill "SKILL.md"))) {
        throw "Nie znaleziono skillu AltirraBridge w $bridgeSkill."
    }
    $previousSkill = $env:ALTIRRA_BRIDGE_SKILLS
    $env:ALTIRRA_BRIDGE_SKILLS = $bridgeSkill
    try {
    foreach ($baseName in @(".agents\skills",".claude\skills")) {
        $base = Join-Path $Project $baseName
        New-Item -ItemType Directory -Force -Path $base | Out-Null

        New-SkillJunction (Join-Path $base "atari8bit") $SkillsRoot
        if ($IncludeMads) {
            New-SkillJunction (Join-Path $base "mads") (Join-Path $SkillsRoot "mads")
        }

        & $VenvPython -m altirra_bridge.install_skills --dest $base --force
        if ($LASTEXITCODE -ne 0) {
            throw "Instalacja skillu altirra-bridge nie powiodla sie."
        }
    }
    }
    finally {
        $env:ALTIRRA_BRIDGE_SKILLS = $previousSkill
    }
}

function Install-BridgePython([string]$Py,[string]$BridgeRoot,[string]$Venv,[string]$SkillsRoot) {
    if (-not (Test-Path (Join-Path $Venv "Scripts\python.exe"))) {
        if ([IO.Path]::GetFileName($Py) -match '^py(\.exe)?$') {
            & $Py -3 -m venv $Venv
        }
        else {
            & $Py -m venv $Venv
        }
        if ($LASTEXITCODE -ne 0) { throw "venv failed" }
    }

    $vp = Join-Path $Venv "Scripts\python.exe"

    & $vp -m pip install --upgrade pip | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "pip upgrade failed" }

    $sdk = Get-ChildItem -LiteralPath $BridgeRoot -Recurse -Directory -ErrorAction Stop |
        Where-Object { $_.FullName -match '[\\/]sdk[\\/]python$' } |
        Select-Object -First 1

    if (-not $sdk) {
        throw "Nie znaleziono AltirraBridge sdk/python."
    }

    & $vp -m pip install $sdk.FullName | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "pip install altirra_bridge failed" }

    $req = Join-Path $SkillsRoot "tests\requirements.txt"
    if (Test-Path $req) {
        & $vp -m pip install -r $req | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "pip install skills requirements failed" }
    }

    return $vp
}

function Update-VSCodeNonInteractive {
    $winget = Command-Path @("winget.exe","winget")
    if (-not $winget) { return }

    Write-Host "Sprawdzanie aktualizacji VS Code..." -ForegroundColor Cyan
    & $winget upgrade --id Microsoft.VisualStudioCode -e --accept-package-agreements --accept-source-agreements --silent --disable-interactivity | Out-Host

    # Brak dostepnej aktualizacji moze zwrocic niezerowy kod w zaleznosci od wersji winget.
    Refresh-Path
}

function Get-VSCodeVersion([string]$Code) {
    $line = ((& $Code --version | Select-Object -First 1).ToString()).Trim()
    try {
        return [version]$line
    }
    catch {
        throw "Nie udalo sie odczytac wersji VS Code: $line"
    }
}

function Test-VSCodeExtension([string]$Code,[string]$ExtensionId) {
    $items = @(& $Code --list-extensions)
    return [bool]($items | Where-Object {
        $_.Trim().ToLowerInvariant() -eq $ExtensionId.ToLowerInvariant()
    })
}

function Install-VSCodeExtension([string]$Code,[string]$ExtensionId,[bool]$Required=$true) {
    if (Test-VSCodeExtension $Code $ExtensionId) {
        Write-Host "VS Code extension already installed: $ExtensionId" -ForegroundColor DarkGray
        return $true
    }

    Write-Host "Installing VS Code extension: $ExtensionId"
    & $Code --install-extension $ExtensionId --force | Out-Host
    $exitCode = $LASTEXITCODE

    if (Test-VSCodeExtension $Code $ExtensionId) {
        return $true
    }

    if ($Required) {
        throw ("Nie udalo sie zainstalowac wymaganego rozszerzenia VS Code: {0} (exit {1})" -f $ExtensionId,$exitCode)
    }

    Write-Warning ("Nie udalo sie zainstalowac opcjonalnego rozszerzenia VS Code: {0}. Agent Mode pozostaje dostepny przez GitHub Copilot Chat." -f $ExtensionId)
    return $false
}

function Install-AIDeveloperTools([string]$Code) {
    Write-Host "Instalacja/aktualizacja narzedzi AI..." -ForegroundColor Cyan

    $env:NPM_CONFIG_FUND = "false"
    $env:NPM_CONFIG_AUDIT = "false"
    $env:NPM_CONFIG_UPDATE_NOTIFIER = "false"

    Update-VSCodeNonInteractive

    $Code = Command-Path @("code.cmd","code.exe","code")
    if (-not $Code) {
        throw "Nie znaleziono CLI VS Code po aktualizacji."
    }

    $vsCodeVersion = Get-VSCodeVersion $Code
    Write-Host ("VS Code: {0}" -f $vsCodeVersion) -ForegroundColor DarkGray

    if ($vsCodeVersion -lt [version]"1.116.0") {
        throw ("VS Code {0} jest zbyt stary. Wymagana jest wersja 1.116 lub nowsza, w ktorej Copilot Chat/Agent jest wbudowany." -f $vsCodeVersion)
    }

    Write-Host "GitHub Copilot Chat/Agent: wbudowany w VS Code >= 1.116" -ForegroundColor DarkGray

    $node = Command-Path @("node.exe","node")
    $npm = Command-Path @("npm.cmd","npm.exe","npm")

    if (-not $node -or -not $npm) {
        $node = Ensure-WingetTool "Node.js LTS" @("node.exe","node") @("OpenJS.NodeJS.LTS")
        Refresh-Path
        $npm = Command-Path @("npm.cmd","npm.exe","npm")
    }

    if (-not $npm) {
        throw "Nie znaleziono npm po instalacji Node.js."
    }

    & $npm install -g "@openai/codex@latest" --no-audit --no-fund | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "Instalacja Codex CLI nie powiodla sie."
    }

    Refresh-Path

    $codex = Command-Path @("codex.cmd","codex.exe","codex")
    if (-not $codex) {
        throw "Codex CLI zainstalowany, ale polecenie codex nie jest widoczne w PATH."
    }

    & $codex --version | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "codex --version nie powiodlo sie."
    }

    Install-VSCodeExtension $Code "openai.chatgpt" $true | Out-Null

    Write-Host "Copilot nie wymaga instalacji rozszerzenia. Po instalacji zaloguj GitHub w VS Code." -ForegroundColor DarkGray
    return $codex
}
