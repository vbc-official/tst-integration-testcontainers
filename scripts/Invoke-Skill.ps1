<#
.SYNOPSIS
PowerShell runner for standalone skill repository tst-integration-testcontainers.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tst-integration-testcontainers'
)

$ErrorActionPreference = 'Stop'
$SkillId = '104'
$SkillSlug = 'tst-integration-testcontainers'
$RepoUrl = 'https://github.com/vbc-official/tst-integration-testcontainers.git'

$RequiredInputs = @(
    @{ Field = 'Backing Services'; Detail = 'Exact Docker images and versions for DB, cache, queue, or object store.' },
    @{ Field = 'Migration Tool'; Detail = 'Command or library to apply schema migrations (Prisma, Alembic, Flyway, Knex).' },
    @{ Field = 'Test Runner'; Detail = 'Language and runner (Vitest/Jest with `testcontainers`, Pytest with `testcontainers-python`, Go, Java).' },
    @{ Field = 'Cleanup Strategy'; Detail = 'Transaction rollback, table truncation, or per-test schema/database isolation.' }
)
$Checklist = @(
    'Testcontainers setup with dynamic port binding and readiness checks.',
    'Real schema migrations executed automatically before integration tests.',
    'Deterministic per-test data cleanup (truncation or transaction rollback).',
    'Clean process exit with zero leaked pools or orphan containers.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Real Database and Queue Integration Tests Using Testcontainers'
            Category = 'Testing, Debugging & Quality'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
