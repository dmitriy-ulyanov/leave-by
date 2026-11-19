param(
    [string]$ApiBaseUrl = '',
    [switch]$Local,
    [string]$Name = 'leave-by-rc1'
)

$root = Join-Path $PSScriptRoot '..'
Set-Location $root

& "$PSScriptRoot\prepare-android.ps1"
if ($LASTEXITCODE -ne 0) { exit 1 }

if (-not (Select-String -Path .gitignore -Pattern '^dist/' -Quiet)) {
    Add-Content .gitignore "`ndist/"
}

$defines = @()
if ($Local) {
    $defines += '--dart-define=STORAGE=local'
} elseif ($ApiBaseUrl -ne '') {
    $defines += "--dart-define=API_BASE_URL=$ApiBaseUrl"
}

flutter test
if ($LASTEXITCODE -ne 0) {
    Write-Error 'Test gagal, APK tidak dibuat.'
    exit 1
}

flutter build apk --release @defines
if ($LASTEXITCODE -ne 0) { exit 1 }

New-Item -ItemType Directory -Force dist | Out-Null
Copy-Item build\app\outputs\flutter-apk\app-release.apk "dist\$Name.apk" -Force
$hash = (Get-FileHash "dist\$Name.apk" -Algorithm SHA256).Hash
Set-Content -Path "dist\$Name.sha256" -Value "$hash  $Name.apk"

Get-Item "dist\$Name.apk" | Select-Object Name, @{n='MB'; e={[math]::Round($_.Length / 1MB, 1)}}
Write-Host "SHA256: $hash"
