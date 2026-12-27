[CmdletBinding()]
param(
 [Parameter(Position=0)][ValidateSet('Build','Test','Negative','Tasks','Client','Server','DebugClient','DebugServer','Clean')][string]$Action='Build',
 [ValidatePattern('^(testing/forge-template|mods-source/valhalla-[a-z0-9-]+)$')][string]$Project='testing/forge-template',
 [ValidateRange(15,14400)][int]$Timeout=1800,
 [ValidatePattern('^[A-Za-z0-9-]+$')][string]$Id=('FG-'+(Get-Date -Format yyyyMMdd-HHmmss))
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$location=Join-Path $root $Project
$wrapper=Join-Path $location 'gradle\wrapper\gradle-wrapper.jar'
if(!(Test-Path -LiteralPath $wrapper)){throw "No wrapper for $Project"}
$candidates=@($env:JAVA_HOME,(Join-Path $root '..\..\runtime\java-runtime-gamma\windows-x64\java-runtime-gamma'))
$javac=Get-Command javac.exe -ErrorAction SilentlyContinue
if($javac){$candidates+=Split-Path (Split-Path $javac.Source)}
$jdk=$null
foreach($candidate in $candidates){
    if(!$candidate -or !(Test-Path "$candidate\bin\javac.exe") -or !(Test-Path "$candidate\release")){continue}
    if(Select-String -Path "$candidate\release" -Pattern '^JAVA_VERSION="17(\.|")' -Quiet){$jdk=(Resolve-Path $candidate).Path;break}
}
if(!$jdk){throw 'Set JAVA_HOME to a Java 17 JDK.'}
$targets=@{Build='build';Test='test --rerun';Negative='test --rerun -PnegativeControl';Tasks='tasks --all';Client='runClient';Server='runServer';DebugClient='runClient --debug-jvm';DebugServer='runServer --debug-jvm';Clean='clean'}
$mutex=[Threading.Mutex]::new($false,'Local\Valhalla-Gradle')
try{$held=$mutex.WaitOne(0)}catch [Threading.AbandonedMutexException]{$held=$true}
if(!$held){$mutex.Dispose(); throw 'Another Valhalla build or test instance is running.'}
$proc=$null
try{
    $logs=Join-Path $root 'testing\logs'
    [void][IO.Directory]::CreateDirectory($logs)
    $out=Join-Path $logs "$Id-$Action.log"
    $si=[Diagnostics.ProcessStartInfo]::new()
    $si.WorkingDirectory=$location
    $si.FileName="$jdk\bin\java.exe"
    $si.Arguments='-Xmx64m -classpath "'+$wrapper+'" org.gradle.wrapper.GradleWrapperMain --no-daemon --max-workers=2 --console=plain '+$targets[$Action]
    $si.UseShellExecute=$false
    $si.CreateNoWindow=$true
    $si.EnvironmentVariables['JAVA_HOME']=$jdk
    $si.EnvironmentVariables['GRADLE_USER_HOME']=Join-Path $root '.local\gradle'
    $si.EnvironmentVariables['JAVA_TOOL_OPTIONS']=($env:JAVA_TOOL_OPTIONS+' -XX:ActiveProcessorCount=2').Trim()
    $si.RedirectStandardOutput=$si.RedirectStandardError=$true
    $proc=[Diagnostics.Process]::Start($si)
    $err=$proc.StandardError.ReadToEndAsync()
    $clock=[Diagnostics.Stopwatch]::StartNew()
    $next=$proc.StandardOutput.ReadLineAsync()
    Write-Host "$Id $Action (Java 17) -> $out"
    while($true){
        if($clock.Elapsed.TotalSeconds -gt $Timeout){throw "Timeout after $Timeout seconds"}
        if(!$next.Wait(250)){continue}
        if($null -eq $next.Result){break}
        $line=$next.Result
        [IO.File]::AppendAllText($out,$line+[Environment]::NewLine)
        Write-Output $line
        $next=$proc.StandardOutput.ReadLineAsync()
    }
    if(!$proc.WaitForExit(5000)){throw 'Wrapper did not exit'}
    $stderr=$err.Result
    if($stderr){
        [IO.File]::AppendAllText($out,$stderr)
        if($proc.ExitCode){[Console]::Error.WriteLine($stderr)}
    }
    if($proc.ExitCode){exit $proc.ExitCode}
    if($Action -eq 'Negative'){throw 'Negative control unexpectedly passed'}
    if($Action -eq 'Build' -and $Project -eq 'testing/forge-template'){
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $jar=Join-Path $location 'build\libs\examplemod-1.0.0.jar'
        $zip=[IO.Compression.ZipFile]::OpenRead($jar)
        try{
            foreach($entry in 'META-INF/mods.toml','META-INF/MANIFEST.MF','pack.mcmeta','com/example/examplemod/ExampleMod.class'){
                if(!$zip.GetEntry($entry)){throw "Missing $entry"}
            }
            $reader=[IO.BinaryReader]::new($zip.GetEntry('com/example/examplemod/ExampleMod.class').Open())
            try{$header=$reader.ReadBytes(8)}finally{$reader.Dispose()}
            if([BitConverter]::ToString($header) -notmatch '^CA-FE-BA-BE-00-00-00-3D$'){throw 'Expected Java 17 class.'}
        }finally{$zip.Dispose()}
        Get-FileHash -LiteralPath $jar -Algorithm SHA256 | Format-List
    }
}finally{
    if($proc){if(!$proc.HasExited){$proc.Kill()};$proc.Dispose()}
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}
