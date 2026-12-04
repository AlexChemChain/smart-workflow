# Zero-clone 1-line PowerShell installer for Smart Workflow
# Usage:
#   irm https://raw.githubusercontent.com/AlexChemChain/smart-workflow/main/scripts/install-remote.ps1 | iex
# Optional env vars before running: $env:SW_TARGET="claude"; $env:SW_LANG="ru"

$ErrorActionPreference = "Stop"
$Target = if ($env:SW_TARGET) { $env:SW_TARGET } else { "antigravity" }
$Lang = if ($env:SW_LANG) { $env:SW_LANG } else { "en" }

$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("smart-workflow-" + [guid]::NewGuid().ToString("N"))
try {
    git clone --depth 1 --quiet https://github.com/AlexChemChain/smart-workflow.git $TmpDir
    & (Join-Path $TmpDir "scripts\install.ps1") -Target $Target -Lang $Lang
} finally {
    if (Test-Path $TmpDir) { Remove-Item -Recurse -Force $TmpDir }
}
