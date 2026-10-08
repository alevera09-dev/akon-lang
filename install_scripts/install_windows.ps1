# ==============================================================
# Zonetic Installer - Windows (PowerShell 5.1+)
#
# Default: sparse checkout - downloads only src/zonc/*, scripts/*
# Complete: run with -Full to get the entire source tree.
#
# Usage:
#   .\install_windows.ps1
#   .\install_windows.ps1 -Full
#   irm  https://raw.githubusercontent.com/alve-dev/zonetic-compiler/refs/heads/main/install_scripts/install_windows.ps1 | iex
#   & ([scriptblock]::Create((irm  https://raw.githubusercontent.com/alve-dev/zonetic-compiler/refs/heads/main/install_scripts/install_windows.ps1))) -Full
# ==============================================================
param([switch]$Full)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

# ------------------------------------------------------------------
# Constants (equivalent to the variables set in main() of the .sh)
# ------------------------------------------------------------------
$InstallDir = Join-Path $env:USERPROFILE '.zonetic'
$ZoncDir    = Join-Path $InstallDir '.zonc'
$ZonvmDir   = Join-Path $InstallDir '.zonvm'
$ScriptsDir = Join-Path $ZoncDir 'scripts'
$Launcher   = Join-Path $ScriptsDir 'zon_launcher.ps1'
$ZonScript  = Join-Path $ScriptsDir 'zon.ps1'

$ZoncRepo  = 'https://github.com/alve-dev/zonetic-lang-tree-walker-version.git'
$ZonvmRepo = 'https://github.com/alve-dev/zonetic-vm.git'

# ------------------------------------------------------------------
# Zonny faces (built with [char] so the file can stay pure ASCII)
# ------------------------------------------------------------------
$FaceNeutral = '[ o_o]'
$FaceSuccess = '[ ^_^]'
$FaceDone    = "[ $([char]0x2310)$([char]0x25A0)_$([char]0x25A0)]b"
$FaceError   = '[ x_x]'
$FacePrompt  = '[ o_0]'

# ------------------------------------------------------------------
# Output helpers
# ------------------------------------------------------------------
function Write-Face {
    param([string]$Face, [string]$Color, [string]$Message)
    if ($Color) { Write-Host $Face -ForegroundColor $Color -NoNewline }
    else        { Write-Host $Face -NoNewline }
    Write-Host " $Message"
}
function Write-Info    { param([string]$m) Write-Face $FaceNeutral $null   $m }
function Write-Ok      { param([string]$m) Write-Face $FaceSuccess 'Green' $m }
function Write-Done    { param([string]$m) Write-Face $FaceDone    'Cyan'  $m }
function Write-Err     { param([string]$m) Write-Face $FaceError   'Red'   $m }
function Write-Separator {
    Write-Host ''
    Write-Host '------------------------------------------------'
    Write-Host ''
}

# ------------------------------------------------------------------
# Helper: read a y/n answer, retrying until valid input is given.
# Returns ONLY 'y' or 'n'.
# ------------------------------------------------------------------
function Read-YesNo {
    param([string]$Prompt)
    $text = $Prompt
    while ($true) {
        Write-Host $FacePrompt -ForegroundColor Yellow -NoNewline
        $answer = (Read-Host " $text").Trim().ToLower()
        if ($answer -eq 'y' -or $answer -eq 'n') { return $answer }
        $text = "Are you feeling okay? I need a (y/n), don't fail me now"
    }
}

# ------------------------------------------------------------------
# Native command helpers
# ------------------------------------------------------------------
function Invoke-Git {
    param([string]$Dir, [string[]]$GitArgs)
    & git -C $Dir @GitArgs
    if ($LASTEXITCODE -ne 0) {
        throw "git $($GitArgs -join ' ') failed (exit code $LASTEXITCODE)"
    }
}

function Test-Command {
    param([string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Test-Python {
    foreach ($candidate in 'python', 'py') {
        if (-not (Test-Command $candidate)) { continue }
        try {
            & $candidate --version *> $null
            if ($LASTEXITCODE -eq 0) { return $true }
        } catch {}
    }
    return $false
}

function Update-SessionPath {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machine;$user"
}

# ------------------------------------------------------------------
# Helper: ensure a tool is installed, offering to install it if missing
# ------------------------------------------------------------------
function Confirm-Tool {
    param([string]$Name, [string]$WingetId, [scriptblock]$Test)

    if (& $Test) { Write-Ok "$Name is ready."; return }

    Write-Info "'$Name' not found."
    $answer = Read-YesNo "'$Name' is missing. Install it now? (y/n)"
    if ($answer -ne 'y') { throw "'$Name' is required. Aborting setup." }

    if (-not (Test-Command 'winget')) {
        throw "winget is not available. Install '$Name' manually and run this script again."
    }

    Write-Info "Installing '$Name'..."
    & winget install --id $WingetId -e --silent `
        --accept-package-agreements --accept-source-agreements | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "winget failed to install '$Name' (exit code $LASTEXITCODE)." }

    Update-SessionPath
    if (-not (& $Test)) {
        throw "'$Name' was installed but is not visible yet. Open a new terminal and run this script again."
    }
    Write-Ok "$Name installed."
}

# ------------------------------------------------------------------
# Handle existing installation directory. Returns $true to continue.
# ------------------------------------------------------------------
function Confirm-InstallDir {
    if (-not (Test-Path $InstallDir)) { return $true }

    $items = @(Get-ChildItem -Path $InstallDir -Force)
    if ($items.Count -eq 0) { return $true }

    Write-Info "$InstallDir is not empty ($($items.Count) files found)."
    $answer = Read-YesNo 'Overwrite its contents? (y/n)'

    if ($answer -eq 'y') {
        Write-Info 'Cleaning directory...'
        $items | Remove-Item -Recurse -Force
        return $true
    }

    Write-Done 'Installation cancelled.'
    return $false
}

# ------------------------------------------------------------------
# Repository syncing
# ------------------------------------------------------------------
function Initialize-Remote {
    param([string]$Dir, [string]$Url)
    Invoke-Git $Dir @('init', '-q')
    $remotes = @(& git -C $Dir remote)
    if ($remotes -contains 'origin') { Invoke-Git $Dir @('remote', 'set-url', 'origin', $Url) }
    else                             { Invoke-Git $Dir @('remote', 'add', 'origin', $Url) }
}

function Sync-CompilerSparse {
    Write-Info 'Syncing compiler with GitHub (sparse checkout)...'
    Initialize-Remote $ZoncDir $ZoncRepo
    Invoke-Git $ZoncDir @('config', 'core.sparseCheckout', 'true')

    $sparseFile = Join-Path $ZoncDir '.git\info\sparse-checkout'
    New-Item -ItemType Directory -Force -Path (Split-Path $sparseFile) | Out-Null
    $noBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllLines($sparseFile, @('src/zonc/*', 'scripts/*', '.gitignore'), $noBom)

    Invoke-Git $ZoncDir @('pull', 'origin', 'main', '--rebase', '-q')
    Write-Ok 'Compiler downloaded.'
}

function Sync-CompilerFull {
    Write-Info 'Cloning full compiler...'
    Invoke-Git $InstallDir @('clone', $ZoncRepo, $ZoncDir, '-q')
    Write-Ok 'Compiler downloaded.'
}

function Sync-Vm {
    Write-Info 'Syncing VM with GitHub...'
    Initialize-Remote $ZonvmDir $ZonvmRepo
    Invoke-Git $ZonvmDir @('pull', 'origin', 'main', '-q')
    Write-Ok 'VM downloaded.'
}

# ------------------------------------------------------------------
# Expose `zon` globally: add scripts\ to the USER PATH (no admin needed)
# ------------------------------------------------------------------
function Add-ZonToPath {
    if (-not (Test-Path $ZonScript)) {
        throw "zon.ps1 not found at $ZonScript -- The compiler clone may have failed."
    }
    if (-not (Test-Path $Launcher)) {
        throw "Launcher not found at $Launcher -- The compiler clone may have failed."
    }

    Write-Info "Adding '$ScriptsDir' to your user PATH..."

    $current = [Environment]::GetEnvironmentVariable('Path', 'User')
    $parts   = @($current -split ';' | Where-Object { $_ })

    if ($parts -contains $ScriptsDir) {
        Write-Info 'Already in PATH.'
    } else {
        $newPath = ($parts + $ScriptsDir) -join ';'
        [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    }

    if (($env:Path -split ';') -notcontains $ScriptsDir) { $env:Path += ";$ScriptsDir" }

    Write-Ok "'zon' command linked."
}

# ------------------------------------------------------------------
# PowerShell refuses to run .ps1 scripts under the default policy
# ------------------------------------------------------------------
function Confirm-ExecutionPolicy {
    $effective = Get-ExecutionPolicy
    if ($effective -ne 'Restricted' -and $effective -ne 'AllSigned') { return }

    Write-Info "ExecutionPolicy is '$effective': 'zon' (a .ps1 script) would be blocked."
    $answer = Read-YesNo 'Set it to RemoteSigned for your user? (y/n)'
    if ($answer -eq 'y') {
        Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
        Write-Ok 'ExecutionPolicy updated.'
    } else {
        Write-Info "Skipped. 'zon' may not run until you change the policy."
    }
}

# ------------------------------------------------------------------
# Main
# ------------------------------------------------------------------
function Main {
    Write-Separator
    Write-Host 'Zonetic Installer v2.0 - Windows' -ForegroundColor Cyan
    Write-Separator

    Write-Info 'Checking dependencies...'
    Confirm-Tool 'git'    'Git.Git'                           { Test-Command 'git' }
    Confirm-Tool 'python' 'Python.Python.3.12'                { Test-Python }
    Confirm-Tool 'g++'    'BrechtSanders.WinLibs.POSIX.UCRT'  { Test-Command 'g++' }

    if (-not (Confirm-InstallDir)) { return }

    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    if ($Full) {
        # git clone needs the target to be absent or empty
        if (Test-Path $ZoncDir) { Remove-Item $ZoncDir -Recurse -Force }
        New-Item -ItemType Directory -Force -Path $ZonvmDir | Out-Null
        Sync-CompilerFull
    } else {
        New-Item -ItemType Directory -Force -Path $ZoncDir, $ZonvmDir | Out-Null
        Sync-CompilerSparse
    }

    Sync-Vm
    Add-ZonToPath
    Confirm-ExecutionPolicy

    Write-Separator
    Write-Done 'Zonetic v2 installed successfully!'
    Write-Done 'Try running: zon vw --vers'
    Write-Done "If it doesn't work, open a new terminal to apply PATH changes."
    Write-Separator
}

try {
    Main
} catch {
    Write-Err $_.Exception.Message
    # No 'exit' here: under `irm | iex` it would close the user's terminal.
}