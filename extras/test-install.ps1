# Runs install.ps1 against a throwaway profile (no fonts, no extensions).
$ErrorActionPreference = 'Stop'
$tmp = Join-Path $env:TEMP "kinetic-test-$(Get-Random)"
$old = $env:USERPROFILE, $env:APPDATA
try {
    $env:USERPROFILE = "$tmp\home"; $env:APPDATA = "$tmp\appdata"
    $settings = "$env:APPDATA\Code\User\settings.json"
    New-Item -ItemType Directory -Force (Split-Path $settings) | Out-Null
    Set-Content $settings "{`n    // keep me`n    `"workbench.colorTheme`": `"Other`",`n    `"git.autofetch`": true,`n    `"chat.fontFamily`": `"Mine`",`n}"

    1..2 | ForEach-Object { & "$PSScriptRoot\install.ps1" -SkipFonts -SkipExtensions 6>$null }

    $text = Get-Content $settings -Raw
    function Assert($ok, $msg) { if (-not $ok) { throw "FAIL: $msg`n$text" } }
    Assert ($text -match '// keep me' -and $text -match 'git\.autofetch') 'existing content lost'
    Assert ($text -match '"workbench\.colorTheme": "Kinetic Ink"' -and $text -notmatch 'Other') 'theme not set'
    Assert ([regex]::Matches($text, 'vscode_custom_css').Count -eq 1) 'imports duplicated or missing'
    Assert (Test-Path "$env:USERPROFILE\.crossnote\style.less") 'style.less missing'
    Assert (Test-Path "$env:USERPROFILE\vscode-themes\kinetic\extras\effects\kinetic.css") 'kinetic.css missing'
    Assert ([regex]::Matches($text, '"editor\.fontFamily"').Count -eq 1) 'font default duplicated or missing'
    Assert ([regex]::Matches($text, '"chat\.fontFamily"').Count -eq 1 -and $text -notmatch 'Mine' -and $text -match 'Inter') 'font not replaced'
    'PASS'
}
finally {
    $env:USERPROFILE, $env:APPDATA = $old
    Remove-Item $tmp -Recurse -Force -ErrorAction Ignore
}
