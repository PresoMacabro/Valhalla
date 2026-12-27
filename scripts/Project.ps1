[CmdletBinding()]
param([Parameter(Mandatory,Position=0)][ValidateSet('Review','Progress','Continuity')][string]$Action,
      [ValidatePattern('^[A-Za-z0-9-]+$')][string]$Id=('VH-'+(Get-Date -Format yyyyMMdd-HHmmss)))
$ErrorActionPreference='Stop'
Set-Location -LiteralPath (Split-Path $PSScriptRoot)
function Invoke-LocalGit {
    & git --no-pager @args
    if($LASTEXITCODE){throw "git $args failed with $LASTEXITCODE"}
}
if($Action -eq 'Review'){
    Invoke-LocalGit status --short --branch --untracked-files=all
    foreach($flags in @('work','index')){
        $opts=@('diff','--no-ext-diff','--no-textconv')
        if($flags -eq 'index'){$opts+='--cached'}
        Invoke-LocalGit @opts --stat
        Invoke-LocalGit @opts --check
    }
    return
}
$board='management/tasks/TASK_BOARD.md'
$current='management/progress/CURRENT_STATUS.md'
if($Action -eq 'Progress'){
    $output="management/reports/$Id.md"
    if(Test-Path $output){throw 'Report ID already exists.'}
    $branch=Invoke-LocalGit branch --show-current
    $count=@(Invoke-LocalGit status --porcelain).Count
    $lines=@("# Progress $Id","","Generated $(Get-Date -Format s) local time on branch $branch. Git reports $count changed entries.","","## Managed Claude runs","")
    foreach($file in Get-ChildItem -Path '.local/agents/*/status.json' -ErrorAction SilentlyContinue){
        $s=Get-Content $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
        $lines+="- $($s.id) / $($s.agent) / $($s.state)"
    }
    $lines+='','## Current milestone',''
    $lines+=Get-Content $current -Encoding UTF8 | Select-Object -Skip 1
    $lines+='','## Task board snapshot',''
    $lines+=Get-Content $board -Encoding UTF8 | Select-Object -Skip 1
    $lines | Set-Content -LiteralPath $output -Encoding UTF8
    Get-Item $output | Select-Object FullName
    return
}
$docs=@('AGENTS.md','CLAUDE.md','README.md','ROADMAP.md','CHANGELOG.md','documentation/PROJECT_CONTEXT.md',
'documentation/architecture/ARCHITECTURE.md','documentation/development/DEVELOPMENT_WORKFLOW.md',
'documentation/development/AGENT_REGISTRY.md','documentation/compatibility/MOD_COMPATIBILITY.md',
'documentation/compatibility/KNOWN_ISSUES.md','documentation/decisions/DECISION_LOG.md',
'benchmarks/baseline/PERFORMANCE_BASELINE.md',$current,$board)
foreach($p in $docs){
    $body=Get-Content -LiteralPath $p -Raw -Encoding UTF8
    if($body.Length -lt 100){throw "Incomplete document $p"}
    foreach($link in [regex]::Matches($body,'\]\(([^)#]+)(?:#[^)]*)?\)')){
        $ref=$link.Groups[1].Value
        if($ref -match '^https?://'){continue}
        $base=Split-Path (Resolve-Path $p).Path
        if(!(Test-Path -LiteralPath (Join-Path $base $ref))){throw "Missing link $p -> $ref"}
    }
}
foreach($s in 'Backlog','Planning','Ready','In Progress','Under Review','Testing','Blocked','Completed'){
    if(!(Select-String -LiteralPath $board -Pattern "^## $s$" -Quiet)){throw "Missing state $s"}
}
foreach($p in '.vscode/tasks.json','.vscode/settings.json','.vscode/launch.json','.vscode/extensions.json','.claude/settings.json'){
    $null=Get-Content $p -Raw -Encoding UTF8 | ConvertFrom-Json
}
foreach($file in Get-ChildItem scripts/*.ps1){
    $errors=$null
    [void][Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$null,[ref]$errors)
    if($errors){throw $errors[0]}
}
$agents=Get-ChildItem .claude/agents/*.md
if($agents.Count -ne 10){throw 'Expected ten profiles.'}
foreach($file in $agents){
    $name=$file.BaseName
    if(!(Select-String $file.FullName -Pattern "^name: $name$" -Quiet) -or !(Select-String -LiteralPath 'documentation/development/AGENT_REGISTRY.md' -SimpleMatch -Pattern $name -Quiet)){throw "Profile mismatch $name"}
}
foreach($probe in 'valhalla-1-1/mods/test.jar','.local/agents/test/report.json','.env','modpack/mods/test.jar','testing/logs/example.log','testing/forge-template/build/libs/test.jar'){
    Invoke-LocalGit check-ignore --quiet --no-index -- $probe
}
foreach($p in 'AGENTS.md','.codex/config.toml','.claude/settings.json','testing/forge-template/gradle/wrapper/gradle-wrapper.jar'){
    if(!(Test-Path $p)){throw "Missing $p"}
    git check-ignore --no-index --quiet -- $p
    if($LASTEXITCODE -ne 1){throw "Unexpected ignore result for $p"}
}
"PASS - $($docs.Count) continuity documents and relative links, 8 states, 10 specialists, scripts, JSON configuration and Git exclusions."
exit 0
