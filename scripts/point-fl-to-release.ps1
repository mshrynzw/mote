# FL Studio の Mote 参照を、開発用の release 成果物へ向ける。
# FL Studio を終了してから実行する。

$ErrorActionPreference = "Stop"

$new = Join-Path $PSScriptRoot "..\target\wrac-plugins\mote\wrac\plugins\release\Mote.vst3\Contents\x86_64-win\Mote.vst3"
$new = [System.IO.Path]::GetFullPath($new)
if (-not (Test-Path $new)) {
    throw "VST3 がありません: $new`n先に third_party/wrac-plugin-template で cargo xtask build してください。"
}

if (Get-Process -Name FL64 -ErrorAction SilentlyContinue) {
    throw "FL Studio が起動中です。終了してから再実行してください。"
}

$old = "C:\Program Files\Common Files\VST3\mote-next.vst3"
$files = @(
    "$env:USERPROFILE\Documents\Image-Line\FL Studio\Presets\Plugin database\Installed\.Plugins.ini",
    "$env:USERPROFILE\Documents\Image-Line\FL Studio\Presets\Plugin database\Installed\Generators\VST3\Mote.nfo",
    "$env:USERPROFILE\Documents\Image-Line\FL Studio\Presets\Plugin database\Installed\Generators\New\Mote.nfo"
)

$utf8 = New-Object System.Text.UTF8Encoding $false
foreach ($f in $files) {
    $text = [System.IO.File]::ReadAllText($f)
    $text2 = $text.Replace($old, $new)
    if ($text2 -eq $text -and $text.Contains($new)) {
        Write-Host "already $f"
        continue
    }
    if ($text2 -eq $text) {
        throw "Mote のパスが見つかりません: $f"
    }
    # WriteAllText は作り直しになることがあり、環境によっては Access Denied になる。
    # 既存ファイルを開いて上書きする。
    $bytes = $utf8.GetBytes($text2)
    $fs = [System.IO.File]::Open(
        $f,
        [System.IO.FileMode]::Open,
        [System.IO.FileAccess]::Write,
        [System.IO.FileShare]::None
    )
    try {
        $fs.SetLength(0)
        $fs.Write($bytes, 0, $bytes.Length)
    } finally {
        $fs.Close()
    }
    Write-Host "updated $f"
}

Write-Host "done -> $new"
