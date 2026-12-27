[CmdletBinding()]
param(
 [Parameter(Mandatory,Position=0)]
 [ValidateSet('Run','Start','Status','Log','Report','Resume','Feedback','Stop','Worker')] [string]$Action,
 [Parameter(Mandatory,Position=1)][ValidatePattern('^[A-Za-z][A-Za-z0-9-]{1,48}$')][string]$Id,
 [string]$Agent='code-reviewer',[string]$Prompt,[string]$Scope,
 [ValidateRange(15,3600)][int]$Timeout=300,[switch]$Low
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
Set-Location -LiteralPath $root
$dir=Join-Path $root ".local\agents\$Id"
$request="$dir\request.json"
$status="$dir\status.json"
$log="$dir\events.log"
$report="$dir\report.json"
$utf8=[Text.UTF8Encoding]::new($false)
function Save-Record($path,$record) {
    $temp="$path.tmp"
    [IO.File]::WriteAllText($temp,($record | ConvertTo-Json -Depth 6),$utf8)
    if(Test-Path -LiteralPath $path){[IO.File]::Replace($temp,$path,"$path.bak")}
    else{[IO.File]::Move($temp,$path)}
}
function Read-Record($path) { [IO.File]::ReadAllText($path,$utf8) | ConvertFrom-Json }
function Add-Event([string]$message) {
    [IO.File]::AppendAllText($log,([DateTime]::UtcNow.ToString('o')+" $message"+[Environment]::NewLine),$utf8)
}
function Get-TaskState {
    $s=Read-Record $status
    if($s.state -eq 'Running'){
        $worker=Get-Process -Id $s.worker -ErrorAction SilentlyContinue
        if(!$worker -or $worker.StartTime.ToUniversalTime().Ticks.ToString() -ne $s.started){$s.state='Interrupted'}
    }
    $s
}
switch($Action){
 'Status' { Get-TaskState | ConvertTo-Json; return }
 'Log' { Get-Content -LiteralPath $log -Tail 25 -Encoding UTF8; return }
 'Report' { if((Get-TaskState).state -ne 'Completed'){throw 'No verified CLI result. Check Status and Log.'}; Read-Record $report | ConvertTo-Json; return }
 'Stop' {
    if((Get-TaskState).state -in 'Queued','Running'){
        [IO.File]::WriteAllText("$dir\cancel",'Stop',$utf8)
        'Cancellation requested. Check Status before assigning another writer.'
    }else{'Task already stopped.'}
    return
 }
}
function Test-Assignment([string]$Agent,[string]$Scope){
    if($Agent -notin (Get-ChildItem .claude/agents/*.md).BaseName){throw 'Unknown specialist.'}
    if($Scope){
        if($Agent -in 'code-reviewer','planetary-engineer','physics-engineer','performance-engineer'){throw 'Read-only specialist.'}
        if($Scope -cnotmatch '^(testing/integration/agent-[a-z0-9-]+|testing/forge-template/src|mods-source/valhalla-[a-z0-9-]+|modpack/(config|defaultconfigs|datapacks|resourcepacks|shaderpacks))(/[a-zA-Z0-9_-]+)*$'){throw 'Use an owned project subdirectory as -Scope.'}
        $part=$root
        foreach($segment in $Scope.Split('/')){
            $part=Join-Path $part $segment
            $item=Get-Item -LiteralPath $part
            if(!$item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Scope must be an existing directory without links.'}
        }
    }
}
$workerMode=$Action -eq 'Worker'
if(!$workerMode){
    if([string]::IsNullOrWhiteSpace($Prompt)){throw 'A nonempty -Prompt is required.'}
    $session=''
    if($Action -in 'Resume','Feedback'){
        if((Get-TaskState).state -ne 'Completed'){throw 'Resume requires a completed task.'}
        $old=Read-Record $request
        $prior=Read-Record $report
        $session=([guid]$prior.session).ToString()
        $Agent=$old.agent
        $Scope=$old.scope
        if($Action -eq 'Feedback'){$Prompt="Correction requested by Codex. $Prompt"}
    }else{
        Test-Assignment $Agent $Scope
        New-Item -ItemType Directory -Path $dir | Out-Null
    }
    $q=[ordered]@{id=$Id;agent=$Agent;scope=$Scope;session=$session;prompt=$Prompt;timeout=$Timeout;low=[bool]$Low}
    Save-Record $request $q
    Save-Record $status @{id=$Id;state='Queued';agent=$Agent}
    Add-Event "$Action queued"
    if($Action -eq 'Start'){
        $argsList='-NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "'+$PSCommandPath+'" Worker '+$Id
        $child=Start-Process -FilePath "$PSHOME\powershell.exe" -ArgumentList $argsList -WindowStyle Hidden -WorkingDirectory $root -RedirectStandardError "$dir\worker.err" -RedirectStandardOutput "$dir\worker.out" -PassThru
        [pscustomobject]@{id=$Id;worker=$child.Id;state='Queued'} | ConvertTo-Json
        return
    }
}
$q=Read-Record $request
$locks=@()
$process=$null
$exit=1
$state='Failed'
function Reserve-Slot($name){
    $m=[Threading.Mutex]::new($false,"Local\Valhalla-$name")
    try{$ok=$m.WaitOne(0)}catch [Threading.AbandonedMutexException]{$ok=$true}
    if($ok){return $m}
    $m.Dispose()
}
try{
    if((Read-Record $status).state -ne 'Queued'){throw 'Task already claimed.'}
    Test-Assignment $q.agent $q.scope
    if($q.id -ne $Id -or $q.timeout -lt 15 -or $q.timeout -gt 3600){throw 'Invalid saved request.'}
    foreach($n in 1..3){$slot=Reserve-Slot "Claude-$n"; if($slot){$locks+=$slot;break}}
    if(!$slot){throw 'Three Claude jobs already active.'}
    if($q.scope){
        $key=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($root.ToLowerInvariant())).Replace('/','-')
        $writer=Reserve-Slot "Writer-$key"
        if(!$writer){throw 'Another writer owns this checkout.'}
        $locks+=$writer
    }
    $state='Running'
    $info=[ordered]@{id=$Id;agent=$q.agent;state=$state;worker=$PID;started=(Get-Process -Id $PID).StartTime.ToUniversalTime().Ticks.ToString();utc=[DateTime]::UtcNow.ToString('o')}
    Save-Record $status $info
    $tools='Read,Glob,Grep'
    $extra=''
    $boundary='Read only.'
    if($q.scope){
        $tools+=',Edit,Write'
        $extra=' --allowedTools "Edit(./'+$q.scope+'/**)" "Write(./'+$q.scope+'/**)"'
        $boundary="Only edit within $($q.scope)/."
    }
    if($q.session){$extra+=' --resume '+([guid]$q.session).ToString()}
    if($q.low){$extra+=' --effort low'}
    if($q.agent -notmatch '^[a-z-]+$'){throw 'Invalid agent.'}
    $si=[Diagnostics.ProcessStartInfo]::new()
    $si.FileName=(Get-Command claude.exe -CommandType Application).Source
    $si.WorkingDirectory=$root
    $si.Arguments="-p --agent $($q.agent) --strict-mcp-config --permission-mode dontAsk --permission-prompts none --output-format stream-json --verbose --tools $tools$extra"
    $si.UseShellExecute=$false
    $si.CreateNoWindow=$true
    $si.RedirectStandardInput=$si.RedirectStandardOutput=$si.RedirectStandardError=$true
    $si.StandardOutputEncoding=$si.StandardErrorEncoding=$utf8
    $process=[Diagnostics.Process]::Start($si)
    $errTask=$process.StandardError.ReadToEndAsync()
    $bytes=$utf8.GetBytes("Task $Id. $boundary $($q.prompt)")
    $process.StandardInput.BaseStream.Write($bytes,0,$bytes.Length)
    $process.StandardInput.Close()
    Add-Event "Started $($q.agent)"
    $clock=[Diagnostics.Stopwatch]::StartNew()
    $result=$null
    $pending=$process.StandardOutput.ReadLineAsync()
    while($true){
        if(Test-Path -LiteralPath "$dir\cancel"){$state='Cancelled';throw 'Stopped by coordinator.'}
        if($clock.Elapsed.TotalSeconds -gt $q.timeout){$state='TimedOut';throw 'Claude timeout.'}
        if(!$pending.Wait(200)){continue}
        $line=$pending.Result
        if($null -eq $line){break}
        $pending=$process.StandardOutput.ReadLineAsync()
        $e=$line | ConvertFrom-Json
        if($e.type -eq 'result'){$result=$e}
        if($e.type -eq 'assistant'){
            foreach($block in $e.message.content){if($block.type -eq 'tool_use'){Add-Event "tool $($block.name)"}}
        }
        Add-Event "$($e.type) $($e.subtype)"
    }
    if(!$process.WaitForExit(5000)){throw 'CLI did not exit.'}
    if($process.ExitCode -ne 0 -or !$result -or $result.is_error -or $result.subtype -ne 'success' -or !$result.result){
        Add-Event "CLI exit $($process.ExitCode), result $($result.subtype)"
        throw 'Claude did not return successful structured output. Check authentication and service availability.'
    }
    $record=[ordered]@{id=$Id;agent=$q.agent;session=([guid]$result.session_id).ToString();turns=$result.num_turns;denials=@($result.permission_denials).Count;result=$result.result}
    Save-Record $report $record
    $state='Completed'
    $exit=0
    $record | ConvertTo-Json
}catch{
    if($state -eq 'Running'){$state='Failed'}
    Add-Event "Failure at line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.GetType().Name)"
    if($_.Exception -is [System.Management.Automation.RuntimeException] -and $_.FullyQualifiedErrorId -eq $_.Exception.Message){Add-Event $_.Exception.Message}
    [Console]::Error.WriteLine("Task $Id $state at line $($_.InvocationInfo.ScriptLineNumber). See Log.")
}finally{
    if($process){
        if(!$process.HasExited){$process.Kill();[void]$process.WaitForExit(5000)}
        $process.Dispose()
    }
    foreach($lock in $locks){$lock.ReleaseMutex();$lock.Dispose()}
    Add-Event $state
    Save-Record $status @{id=$Id;agent=$q.agent;state=$state;exit=$exit;utc=[DateTime]::UtcNow.ToString('o')}
}
exit $exit
