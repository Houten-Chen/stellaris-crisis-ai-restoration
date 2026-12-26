@echo off
setlocal DisableDelayedExpansion
set "BFO_FILE=%~f0"
set "BFO_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:BFO_FILE); & ([scriptblock]::Create($s.Substring($s.IndexOf('# BFO'+'-BEGIN'))))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "rc=%errorlevel%"
if "%~1"=="" pause
exit /b %rc%
# BFO-BEGIN
$root=[IO.Path]::GetDirectoryName($env:BFO_FILE)
$mode=$env:BFO_MODE
Write-Host 'Behemoth Finale Once 0.1.0 | Standalone miscellaneous fix'
Write-Host '1 Install   2 Restore file   3 Check only   Enter Quit'
Write-Host 'Close Stellaris before installing or restoring. This changes the checksum.'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2','3'){return}
if($mode -in '1','2'){
 if(Get-Process -Name stellaris -ErrorAction SilentlyContinue){throw 'Close Stellaris before changing its scripts.'}
}
$path=Join-Path $root 'events/biogenesis_crisis_events.txt'
$backup=Join-Path $root 'MISC-BFO-010-events-biogenesis_crisis_events.txt.bak'
# Latin-1 maps every byte reversibly, preserving UTF-8 BOMs and line endings.
$enc=[Text.Encoding]::GetEncoding(28591)

function Get-BfoPatched([string]$text){
 # Ignore braces and identifiers inside comments or quoted text.
 $mask=[regex]::Replace($text,'"(?:\\.|[^"\\])*"|#[^\r\n]*',{param($m) ' '*$m.Length})
 $events=[regex]::Matches($mask,'(?m)^country_event[ \t]*=[ \t]*\{\s*id[ \t]*=[ \t]*biocrisis\.190[ \t]*\r?$')
 if($events.Count -ne 1){throw 'Expected exactly one country_event biocrisis.190.'}
 $start=$events[0].Index
 $open=$mask.IndexOf('{',$start)
 $end=$open+1;$depth=1
 while($depth -gt 0 -and $end -lt $mask.Length){
  if($mask[$end] -eq '{'){$depth++}
  if($mask[$end] -eq '}'){$depth--}
  $end++
 }
 if($depth -ne 0){throw 'Unbalanced biocrisis.190 block.'}
 $body=$mask.Substring($start,$end-$start)
 if($body -notmatch 'set_country_flag\s*=\s*king_of_monsters_achievement\b'){
  throw 'The native first-display flag setter is missing.'
 }
 $triggers=[regex]::Matches($body,'(?m)^[ \t]+trigger[ \t]*=[ \t]*\{')
 if($triggers.Count -ne 1){throw 'Expected exactly one trigger block in biocrisis.190.'}
 $triggerStart=$triggers[0].Index
 $triggerEnd=$body.IndexOf('{',$triggerStart)+1;$depth=1
 while($depth -gt 0 -and $triggerEnd -lt $body.Length){
  if($body[$triggerEnd] -eq '{'){$depth++}
  if($body[$triggerEnd] -eq '}'){$depth--}
  $triggerEnd++
 }
 if($depth -ne 0){throw 'Unbalanced biocrisis.190 trigger.'}
 $trigger=$body.Substring($triggerStart,$triggerEnd-$triggerStart)
 if($trigger -notmatch 'NOT\s*=\s*\{\s*has_country_flag\s*=\s*behemoth_victory\s*\}'){
  throw 'The native victory condition is missing.'
 }
 $anchors=[regex]::Matches($trigger,'(?m)^(?<indent>[ \t]+)has_country_flag[ \t]*=[ \t]*finished_behemoth_situation[ \t]*(?<nl>\r?\n)')
 if($anchors.Count -ne 1){throw 'Expected exactly one finished-situation condition.'}
 $guards=[regex]::Matches($trigger,'NOT\s*=\s*\{\s*has_country_flag\s*=\s*king_of_monsters_achievement\s*\}')
 $flagRefs=[regex]::Matches($trigger,'\bking_of_monsters_achievement\b')
 if($guards.Count -eq 1 -and $flagRefs.Count -eq 1){return $text}
 if($flagRefs.Count -ne 0){throw 'Unexpected existing first-display flag condition.'}
 $anchor=$anchors[0]
 $insert=$anchor.Groups['indent'].Value+'NOT = { has_country_flag = king_of_monsters_achievement }'+$anchor.Groups['nl'].Value
 return $text.Insert($start+$triggerStart+$anchor.Index+$anchor.Length,$insert)
}

function Set-BfoFile([string]$content){
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 try{
  [IO.File]::WriteAllBytes($tmp,$enc.GetBytes($content))
  [IO.File]::Replace($tmp,$path,[NullString]::Value)
 }finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
 if($enc.GetString([IO.File]::ReadAllBytes($path)) -cne $content){throw 'File verification failed.'}
}

$current=$enc.GetString([IO.File]::ReadAllBytes($path))
if($mode -eq '2'){
 if(-not [IO.File]::Exists($backup)){throw 'No original backup exists for this installer.'}
 $original=$enc.GetString([IO.File]::ReadAllBytes($backup))
 $expected=Get-BfoPatched $original
 if($expected -ceq $original){throw 'The backup already contains the fix; refusing restoration.'}
 if($current -ceq $original){Write-Host 'Already restored. Backup retained.';return}
 if($current -cne $expected){throw 'The game file changed after installation. Refusing to overwrite later edits.'}
 Set-BfoFile $original
 Write-Host 'Restored the exact original bytes. Backup retained.'
 return
}
$patched=Get-BfoPatched $current
if($patched -ceq $current){Write-Host 'The one-time guard is already present. Nothing changed.';return}
if($mode -eq '3'){Write-Host 'Required code blocks match. One guard line would be added. No files written.';return}
if([IO.File]::Exists($backup)){
 if($enc.GetString([IO.File]::ReadAllBytes($backup)) -cne $current){throw 'An older, different backup exists. Refusing to overwrite it.'}
}else{
 $stream=[IO.File]::Open($backup,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
 try{$bytes=$enc.GetBytes($current);$stream.Write($bytes,0,$bytes.Length)}finally{$stream.Dispose()}
}
Set-BfoFile $patched
Write-Host 'Installed: biocrisis.190 can display only once per country.'
Write-Host 'Restart Stellaris to load the script. Existing duplicate projects are not removed.'
