param([string]$Repo = 'dmitriy-ulyanov/leave-by')

$file = Join-Path $PSScriptRoot '..\docs\issues.json'
$issues = [System.IO.File]::ReadAllText($file) | ConvertFrom-Json

gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Error 'Belum masuk ke GitHub CLI. Jalankan: gh auth login (pilih login lewat browser).'
    exit 1
}

gh label create security --color D93F0B --description 'Masalah keamanan' --force --repo $Repo | Out-Null

$utf8 = New-Object System.Text.UTF8Encoding $false
foreach ($issue in $issues) {
    $tmp = [System.IO.Path]::GetTempFileName()
    [System.IO.File]::WriteAllText($tmp, $issue.body, $utf8)
    gh issue create --repo $Repo --title $issue.title --body-file $tmp --label ($issue.labels -join ',')
    Remove-Item $tmp
}
