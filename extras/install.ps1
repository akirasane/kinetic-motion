param([switch]$SkipFonts, [switch]$SkipExtensions)
$ErrorActionPreference = 'Stop'
$target = "$env:USERPROFILE\vscode-themes\kinetic\extras"
$settings = "$env:APPDATA\Code\User\settings.json"

if (-not $SkipFonts) {
    $userFonts = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
    New-Item -ItemType Directory -Force $userFonts | Out-Null
    foreach ($f in Get-ChildItem "$PSScriptRoot\fonts\*.ttf") {
        if ((Test-Path "$userFonts\$($f.Name)") -or (Test-Path "$env:WINDIR\Fonts\$($f.Name)")) { continue }
        Copy-Item $f.FullName $userFonts
        New-ItemProperty 'HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' -Name "$($f.BaseName) (TrueType)" -Value "$userFonts\$($f.Name)" -PropertyType String -Force | Out-Null
    }
}

if (-not $SkipExtensions) {
    # Zip: vsix sits beside this script. Repo: one level up.
    $vsix = Get-ChildItem "$PSScriptRoot\kinetic-motion-*.vsix", "$PSScriptRoot\..\kinetic-motion-*.vsix" |Sort-Object { [version]($_.BaseName -replace '^kinetic-motion-') } | Select-Object -Last 1
    foreach ($ext in $vsix.FullName, 'shd101wyy.markdown-preview-enhanced', 'be5invis.vscode-custom-css') {
        code --install-extension $ext --force
        if ($LASTEXITCODE) { throw "Could not install $ext" }
    }
}

$stamp = Get-Date -Format yyyyMMdd-HHmmss
function Backup-File($path) { if (Test-Path $path) { Copy-Item $path "$path.$stamp.bak" } }

$less = "$env:USERPROFILE\.crossnote\style.less"
New-Item -ItemType Directory -Force (Split-Path $less), "$target\effects" | Out-Null
Backup-File $less
Copy-Item "$PSScriptRoot\media\mpe-style.less" $less -Force

if ($PSScriptRoot -ne $target) {
    Backup-File "$target\effects\kinetic.css"
    Copy-Item "$PSScriptRoot\effects\kinetic.css" "$target\effects\kinetic.css" -Force
}

# Text edit, not JSON round-trip: keeps the user's comments and other values
New-Item -ItemType Directory -Force (Split-Path $settings) | Out-Null
Backup-File $settings
$json = if (Test-Path $settings) { [IO.File]::ReadAllText($settings) } else { '' }
if (-not $json.Trim()) { $json = "{`n}" }
function Add-Setting($text, $line) { ([regex]'\{').Replace($text, "{`n    $line,", 1) }

$theme = '"workbench.colorTheme": "Kinetic Ink"'
if ($json -match '"workbench\.colorTheme"\s*:\s*"[^"]*"') { $json = $json.Replace($Matches[0], $theme) }
else { $json = Add-Setting $json $theme }

# Kinetic fonts replace earlier values; motion settings you already have win
$mono = "`"'JetBrains Mono', 'IBM Plex Sans Thai', ui-monospace, monospace`""
$sans = "`"Inter, 'IBM Plex Sans Thai', system-ui, sans-serif`""
$fonts = [ordered]@{
    'editor.fontFamily' = $mono; 'terminal.integrated.fontFamily' = $mono
    'markdown.preview.fontFamily' = $sans; 'chat.fontFamily' = $sans
}
foreach ($key in $fonts.Keys) {
    $line = "`"$key`": $($fonts[$key])"
    $found = [regex]::Match($json, "`"$([regex]::Escape($key))`"\s*:\s*`"(\\.|[^`"\\])*`"")
    if ($found.Success) { $json = $json.Replace($found.Value, $line) } else { $json = Add-Setting $json $line }
}
$defaults = [ordered]@{
    'editor.cursorSmoothCaretAnimation' = '"on"'; 'editor.cursorBlinking' = '"smooth"'
    'editor.smoothScrolling' = 'true'; 'workbench.list.smoothScrolling' = 'true'; 'terminal.integrated.smoothScrolling' = 'true'
}
foreach ($key in $defaults.Keys) {
    if (-not $json.Contains("`"$key`"")) { $json = Add-Setting $json "`"$key`": $($defaults[$key])" }
}

$css = ([uri]"$target\effects\kinetic.css").AbsoluteUri
if ($json -notmatch '"vscode_custom_css\.imports"') { $json = Add-Setting $json "`"vscode_custom_css.imports`": [`"$css`"]" }
elseif (-not $json.Contains($css)) { Write-Warning "vscode_custom_css.imports already exists. Add this entry yourself: $css" }
[IO.File]::WriteAllText($settings, $json)

Write-Host @"
Done. Close every VS Code window and open it again.
Optional UI effects: run 'Enable Custom CSS and JS' from the command palette.
This patches VS Code's own files, so VS Code will report a corrupt installation.
Font settings now use the Kinetic fonts. Motion settings you already had were left unchanged.
"@
