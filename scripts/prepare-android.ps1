$manifest = Join-Path $PSScriptRoot '..\android\app\src\main\AndroidManifest.xml'
if (-not (Test-Path $manifest)) {
    Write-Error 'AndroidManifest.xml tidak ditemukan. Jalankan dari repo Flutter yang punya folder android.'
    exit 1
}
$utf8 = New-Object System.Text.UTF8Encoding $false
$text = [System.IO.File]::ReadAllText($manifest)
$changed = $false

if ($text -notmatch 'android.permission.INTERNET') {
    $text = $text -replace '(<manifest[^>]*>)', "`$1`r`n    <uses-permission android:name=`"android.permission.INTERNET`"/>"
    Write-Host 'Izin INTERNET ditambahkan.'
    $changed = $true
} else {
    Write-Host 'Izin INTERNET sudah ada.'
}

if ($text -match 'android:label="leave_by"') {
    $text = $text -replace 'android:label="leave_by"', 'android:label="Leave By"'
    Write-Host 'Label aplikasi diubah menjadi Leave By.'
    $changed = $true
}

if ($changed) { [System.IO.File]::WriteAllText($manifest, $text, $utf8) }
