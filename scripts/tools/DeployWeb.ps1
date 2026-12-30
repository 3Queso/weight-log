$ErrorActionPreference = "Stop"

# CONFIGURATION
$Root = (Resolve-Path "$PSScriptRoot/../..").Path
$Build = Join-Path $Root "builds/web"
$Branch = "gh-pages"
$Temp = Join-Path ([System.IO.Path]::GetTempPath()) `
    ("weightlog-" + [guid]::NewGuid())

$Required = @(
    "index.html", "index.js", "index.wasm",
    "index.pck", "version.json", "service-worker.js",
    "manifest.webmanifest", "styles.css",
    "loader.js", "pwa.js", "updater.js",
    "offline.html", "assets/logo.svg",
    "assets/icons/icon-192.png",
    "assets/icons/icon-512.png",
    "assets/icons/icon-maskable-512.png",
    "assets/icons/apple-touch-icon.png"
)

# GIT
$GitCommand = Get-Command git -ErrorAction SilentlyContinue

if ($GitCommand) {
    $Git = $GitCommand.Source
} else {
    $Git = Get-ChildItem `
        "$env:LOCALAPPDATA\GitHubDesktop\app-*\resources\app\git\cmd\git.exe" `
        -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1 -ExpandProperty FullName
}

if (!$Git) {
    throw "Git not found. Install Git or GitHub Desktop."
}

Write-Host "[OK] Git located" -ForegroundColor Green

function Invoke-Git {
    & $Git @args
    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed: $args"
    }
}

# VALIDATION
Set-Location $Root

foreach ($File in $Required) {
    if (!(Test-Path (Join-Path $Build $File))) {
        throw "Missing build file: $File"
    }
}

$Release = Get-Content "$Build/version.json" -Raw |
    ConvertFrom-Json
$Version = $Release.version

if (!$Version) {
    throw "Invalid release version."
}

$Worker = Get-Content "$Build/service-worker.js" -Raw
$Html = Get-Content "$Build/index.html" -Raw

if ($Worker.Contains("__APP_VERSION__") -or
    $Html.Contains("__APP_VERSION__")) {
    throw "Run PrepareWebBuild.gd before deploying."
}

$Origin = Invoke-Git remote get-url origin

# DEPLOYMENT
Write-Host "`nWEIGHTLOG | WEB DEPLOYMENT" -ForegroundColor Yellow
Write-Host "Version: $Version"
Write-Host "Branch: $Branch"

try {
    Invoke-Git clone --no-checkout $Origin $Temp
    Set-Location $Temp

    $RemoteBranch = Invoke-Git branch -r --list "origin/$Branch"

    if ($RemoteBranch) {
        Invoke-Git checkout -b $Branch "origin/$Branch"
        Invoke-Git rm -r --ignore-unmatch .
    } else {
        Invoke-Git checkout --orphan $Branch
        Invoke-Git rm -r --cached --ignore-unmatch .
    }

    Copy-Item "$Build/*" $Temp -Recurse -Force

    Get-ChildItem $Temp -Recurse -File -Filter "*.import" |
        Remove-Item -Force

    New-Item ".nojekyll" -ItemType File -Force | Out-Null

    Invoke-Git add -A

    $Changes = Invoke-Git status --porcelain

    if ($Changes) {
        Invoke-Git commit -m "Deploy WeightLog v$Version"
    }

    Invoke-Git push origin $Branch

    Write-Host "`nDEPLOYMENT COMPLETE" -ForegroundColor Green
    Write-Host "https://3queso.github.io/weight-log/"
} finally {
    Set-Location $Root

    if (Test-Path $Temp) {
        Remove-Item $Temp -Recurse -Force
    }
}
