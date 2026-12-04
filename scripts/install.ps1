param(
    [ValidateSet("antigravity", "claude", "agents", "cursor", "codex")]
    [string]$Target = "antigravity",
    [ValidateSet("en", "ru")]
    [string]$Lang = "en"
)

$ErrorActionPreference = "Stop"
$RepoDir = Split-Path -Parent $PSScriptRoot

if ($Lang -eq "ru") {
    $SrcRules = Join-Path $RepoDir "i18n\ru\rules\AGENTS.md"
    $SrcSkill = Join-Path $RepoDir "i18n\ru\skills\smart-workflow"
} else {
    $SrcRules = Join-Path $RepoDir "rules\AGENTS.md"
    $SrcSkill = Join-Path $RepoDir "skills\smart-workflow"
}

switch ($Target) {
    "antigravity" {
        $Dest = Join-Path $HOME ".gemini\config\plugins\smart-workflow"
        New-Item -ItemType Directory -Force -Path (Join-Path $Dest "rules") | Out-Null
        New-Item -ItemType Directory -Force -Path (Join-Path $Dest "skills") | Out-Null
        Copy-Item (Join-Path $RepoDir "plugin.json") (Join-Path $Dest "plugin.json") -Force
        Copy-Item $SrcRules (Join-Path $Dest "rules\AGENTS.md") -Force
        $SkillDest = Join-Path $Dest "skills\smart-workflow"
        if (Test-Path $SkillDest) { Remove-Item -Recurse -Force $SkillDest }
        Copy-Item -Recurse $SrcSkill $SkillDest
        Write-Host "Installed Smart Workflow ($Lang) to Antigravity plugin: $Dest"
    }
    "claude" {
        New-Item -ItemType Directory -Force -Path ".claude\skills" | Out-Null
        if (Test-Path ".claude\skills\smart-workflow") { Remove-Item -Recurse -Force ".claude\skills\smart-workflow" }
        Copy-Item -Recurse $SrcSkill ".claude\skills\smart-workflow"
        Add-Content -Path "CLAUDE.md" -Value "`n$(Get-Content $SrcRules -Raw)"
        Write-Host "Installed Smart Workflow ($Lang) to .claude\skills\smart-workflow and CLAUDE.md"
    }
    default {
        New-Item -ItemType Directory -Force -Path ".agents\skills" | Out-Null
        if (Test-Path ".agents\skills\smart-workflow") { Remove-Item -Recurse -Force ".agents\skills\smart-workflow" }
        Copy-Item -Recurse $SrcSkill ".agents\skills\smart-workflow"
        Add-Content -Path "AGENTS.md" -Value "`n$(Get-Content $SrcRules -Raw)"
        Write-Host "Installed Smart Workflow ($Lang) to .agents\skills\smart-workflow and AGENTS.md"
    }
}
