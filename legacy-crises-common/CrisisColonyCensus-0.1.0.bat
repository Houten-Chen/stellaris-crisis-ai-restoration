@echo off
setlocal DisableDelayedExpansion
set "SCAR_FILE=%~f0"
set "SCAR_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:SCAR_FILE); & ([scriptblock]::Create($s.Substring($s.IndexOf('# SCAR'+'-BEGIN'))))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "rc=%errorlevel%"
if "%~1"=="" pause
exit /b %rc%
# SCAR-BEGIN
$root=[IO.Path]::GetDirectoryName($env:SCAR_FILE)
$mode=$env:SCAR_MODE

Write-Host 'Crisis Colony Census 0.1.0 | Windows 4.6.2'
Write-Host 'Close Stellaris. Keep a separate save. This changes the checksum.'
Write-Host '1 Install   2 Restore files   3 Check only   Enter Quit'
Write-Host 'Statistics only; this patch creates no fleet locks.'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2','3'){return}
$enc=[Text.Encoding]::GetEncoding(28591)
$plan=[ordered]@{}
$targets=@(
'events/ctcensus.txt','common/on_actions/ctcensus.txt','events/pscensus.txt','common/on_actions/pscensus.txt','events/crisis_events_1.txt','events/crisis_events_3.txt'
)
function Get-ScarBackup($rel){Join-Path $root ('CCC-010-'+$rel.Replace('/','-')+'.bak')}
function Set-ScarFile($path,$content){
 if($null -eq $content){[IO.File]::Delete($path);return}
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 try{
  [IO.File]::WriteAllBytes($tmp,$enc.GetBytes([string]$content))
  if([IO.File]::Exists($path)){[IO.File]::Replace($tmp,$path,[NullString]::Value)}
  else{[IO.File]::Move($tmp,$path)}
 }finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
if($mode -in '1','3'){
$files=[ordered]@{
 'events/ctcensus.txt'=@'
namespace = ctcensus

# One galaxy-wide census per monthly pulse. No historical +1/-1 bookkeeping.
event = {
 id = ctcensus.1
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  random_country = {
   limit = { has_event_chain = ai_crisis_chain }
   country_event = { id = ctcensus.2 }
  }
 }
}

# ROOT holds this month's snapshot; all countries with the chain receive it.
country_event = {
 id = ctcensus.2
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_event_chain = ai_crisis_chain }
 immediate = {
  set_variable = { which = ctcensus_total value = 0 }
  every_country = {
   limit = { is_country_type = ai_empire }
   export_trigger_value_to_variable = {
    trigger = count_owned_colony
    parameters = {
     limit = {
      NOT = { is_planet_class = pc_ai }
      exists = controller
      controller = { is_same_value = prev.owner }
     }
    }
    variable = ctcensus_owned
    rounded = yes
   }
   root = { change_variable = { which = ctcensus_total value = prev.ctcensus_owned } }
   clear_variable = ctcensus_owned
  }
  every_country = {
   limit = { has_event_chain = ai_crisis_chain }
   set_variable = { which = ctcensus_total value = root.ctcensus_total }
   reset_event_chain_counter = { event_chain = ai_crisis_chain counter = assimilated_worlds }
   add_event_chain_counter = {
    event_chain = ai_crisis_chain
    counter = assimilated_worlds
    amount = ctcensus_total
   }
  }
 }
}
'@
 'common/on_actions/ctcensus.txt'=@'
on_monthly_pulse = { events = { ctcensus.1 } }
'@
 'events/pscensus.txt'=@'
namespace = pscensus

# One galaxy-wide census per monthly pulse. No historical +1/-1 bookkeeping.
event = {
 id = pscensus.1
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  random_country = {
   limit = { has_event_chain = prethoryn_scourge_chain }
   country_event = { id = pscensus.2 }
  }
 }
}

# ROOT holds this month's snapshot; all countries with the chain receive it.
country_event = {
 id = pscensus.2
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_event_chain = prethoryn_scourge_chain }
 immediate = {
  set_variable = { which = pscensus_total value = 0 }
  set_variable = { which = pscensus_destroyed value = 0 }
  every_country = {
   limit = { is_country_type = swarm }
   export_trigger_value_to_variable = {
    trigger = count_owned_colony
    parameters = {
     limit = {
      is_planet_class = pc_infested
      exists = controller
      controller = { is_same_value = prev.owner }
     }
    }
    variable = pscensus_owned
    rounded = yes
   }
   root = { change_variable = { which = pscensus_total value = prev.pscensus_owned } }
   clear_variable = pscensus_owned
  }
  every_galaxy_planet = {
   # This persistent per-planet flag is membership in the previous monthly snapshot.
   # Do not import the earlier callback-based losses: that ledger included conversion artifacts.
   if = {
    limit = {
     has_planet_flag = pscensus_prev_month
     OR = { is_colony = no NOT = { is_planet_class = pc_infested } }
    }
    if = {
     limit = { NOT = { is_variable_set = pscensus_month_losses } }
     set_variable = { which = pscensus_month_losses value = 0 }
    }
    change_variable = { which = pscensus_month_losses value = 1 }
   }
   # Ownership/control changes alone are not proof of physical destruction.
   remove_planet_flag = pscensus_prev_month
   if = {
    limit = { is_colony = yes is_planet_class = pc_infested exists = owner owner = { is_country_type = swarm } }
    set_planet_flag = pscensus_prev_month
   }
   if = {
    limit = { is_variable_set = pscensus_month_losses }
    root = { change_variable = { which = pscensus_destroyed value = prev.pscensus_month_losses } }
   }
  }
  every_country = {
   limit = { has_event_chain = prethoryn_scourge_chain }
   set_variable = { which = pscensus_total value = root.pscensus_total }
   set_variable = { which = pscensus_destroyed value = root.pscensus_destroyed }
   reset_event_chain_counter = { event_chain = prethoryn_scourge_chain counter = infested_worlds_cleansed }
   add_event_chain_counter = { event_chain = prethoryn_scourge_chain counter = infested_worlds_cleansed amount = pscensus_destroyed }
   reset_event_chain_counter = { event_chain = prethoryn_scourge_chain counter = infested_worlds }
   add_event_chain_counter = {
    event_chain = prethoryn_scourge_chain
    counter = infested_worlds
    amount = pscensus_total
   }
  }
 }
}

# Retired callbacks stay defined for events already queued in existing saves.
# Only the monthly snapshot comparison may change destruction history.
carrier_event = {
 id = pscensus.3
 hide_window = yes
 is_triggered_only = yes
 immediate = { }
}
carrier_event = {
 id = pscensus.4
 hide_window = yes
 is_triggered_only = yes
 immediate = { }
}
carrier_event = {
 id = pscensus.5
 hide_window = yes
 is_triggered_only = yes
 immediate = { }
}
carrier_event = {
 id = pscensus.6
 hide_window = yes
 is_triggered_only = yes
 immediate = { }
}
'@
 'common/on_actions/pscensus.txt'=@'
on_monthly_pulse = { events = { pscensus.1 } }
'@
}
foreach($key in $files.Keys){$plan[$key]=$files[$key]+[Environment]::NewLine}

function Edit-ReleaseBlock($text,$id,$replacement,$removeCounter,$amount,$anchor){
 $nl=if($text.Contains("`r`n")){"`r`n"}else{"`n"}
 $mask=[regex]::Replace($text,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $pat='(?m)^\s*(?:country_|carrier_|system_)?event\s*=\s*\{\s*id\s*=\s*'+[regex]::Escape($id)+'\b\s+(?:hide_window|title)\s*='
 $hits=[regex]::Matches($mask,$pat)
 if($hits.Count -ne 1){throw "Expected one $id definition."}
 $a=$hits[0].Index;$b=$mask.IndexOf('{',$a)+1;$depth=1
 while($depth -gt 0 -and $b -lt $mask.Length){if($mask[$b] -eq '{'){$depth++};if($mask[$b] -eq '}'){$depth--};$b++}
 if($depth){throw "Unbalanced $id definition."}
 $event=$text.Substring($a,$b-$a);$em=$mask.Substring($a,$b-$a)
 if($anchor -and $em -notmatch $anchor){throw "Missing required code block in $id."}
 if($removeCounter){
  $p='\s*every_country\s*=\s*\{\s*limit\s*=\s*\{\s*has_event_chain\s*=\s*"?ai_crisis_chain"?\s*\}\s*add_event_chain_counter\s*=\s*\{\s*event_chain\s*=\s*"?ai_crisis_chain"?\s*counter\s*=\s*"?assimilated_worlds"?\s*amount\s*=\s*'+$amount+'\s*\}\s*\}'
  $matches=[regex]::Matches($em,$p)
  if($matches.Count -eq 0){if($em -match 'assimilated_worlds'){throw "Unrecognized counter block in $id."};return $text}
  if($matches.Count -ne 1){throw "Ambiguous counter block in $id."}
  $h=$matches[0];$replacement=$event.Remove($h.Index,$h.Length).Insert($h.Index,"`n`t`t# Assimilated worlds are recomputed by the monthly ctcensus event.`n")
 }
 $replacement=[regex]::Replace([string]$replacement,"\r?\n",$nl)
 return $text.Remove($a,$b-$a).Insert($a,[string]$replacement)
}
function Read-ReleaseSource($rel){
 if($plan.Contains($rel)){return $plan[$rel]}
 return $enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $rel)))
}

$censusDefinitions=ConvertFrom-Json @'
{
  "crisis.215": "carrier_event = {\n\tid = crisis.215\n\thide_window = yes\n\n\tis_triggered_only = yes\n\n\timmediate = {\n\t\tif = {\n\t\t\tlimit = { exists = orbital_defence }\n\t\t\tdestroy_fleet = orbital_defence\n\t\t\tset_planet_flag = ruined_orbital_ring_planet\n\t\t\tsolar_system = {\n\t\t\t\tspawn_megastructure = {\n\t\t\t\t\ttype = orbital_ring_ruined\n\t\t\t\t\tplanet = prev\n\t\t\t\t}\n\t\t\t}\n\t\t}\n\t\tcarrier_event = { id = pscensus.3 }\n\t}\n}",
  "crisis.216": "carrier_event = {\n id = crisis.216\n hide_window = yes\n is_triggered_only = yes\n immediate = { carrier_event = { id = pscensus.4 } }\n}",
  "crisis.220": "system_event = {\n id = crisis.220\n hide_window = yes\n is_triggered_only = yes\n immediate = {\n  every_system_planet = {\n   limit = { is_planet_class = pc_infested }\n   carrier_event = { id = pscensus.4 }\n  }\n }\n}",
  "crisis.225": "event = {\n id = crisis.225\n hide_window = yes\n is_triggered_only = yes\n # Retain the vanilla event ID; pscensus.1 owns the independent monthly pulse.\n immediate = { }\n}"
}
'@

$rel='events/crisis_events_1.txt'
$source=Read-ReleaseSource $rel
foreach($id in @('crisis.215','crisis.216','crisis.220','crisis.225')){
 $source=Edit-ReleaseBlock $source $id $censusDefinitions.$id $false 0 ''
}
$plan[$rel]=$source
$rel='events/crisis_events_3.txt'
$source=Read-ReleaseSource $rel
$source=Edit-ReleaseBlock $source 'crisis.2042' '' $true -1 'kill_all_pop\s*=\s*yes'
$source=Edit-ReleaseBlock $source 'crisis.2044' '' $true 1 'create_pop_group\s*=\s*\{'
$plan[$rel]=$source
 foreach($rel in $targets){
  if(!$plan.Contains($rel) -or !$plan[$rel]){throw "Missing output: $rel"}
 }
 if($mode -eq '3'){Write-Host 'Required blocks matched. No files written.';return}
}elseif($mode -eq '4'){
 $switches=@{}
 foreach($key in $switches.Keys){
  $rel="common/scripted_triggers/$key.txt"
  $bak=Get-ScarBackup $rel
  if(!([IO.File]::Exists($bak) -or [IO.File]::Exists($bak+'.added'))){continue}
  $src=$enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $rel)))
  $name=$switches[$key]
  $plan[$rel]=$src.Replace("$name = { always = yes }","$name = { always = no }")
  if(!$plan[$rel].Contains("$name = { always = no }")){throw "Missing release switch in $rel"}
 }
}else{
 foreach($rel in $targets){
  $bak=Get-ScarBackup $rel
  if([IO.File]::Exists($bak)){$plan[$rel]=$enc.GetString([IO.File]::ReadAllBytes($bak))}
  elseif([IO.File]::Exists($bak+'.added')){$plan[$rel]=$null}
 }
}
if(!$plan.Count){Write-Host 'No installation found.';return}
$prior=@{}
$created=@()
$written=@()
try{
 foreach($rel in $plan.Keys){
  $path=Join-Path $root $rel
  $bak=Get-ScarBackup $rel
  $prior[$rel]=$null
  if([IO.File]::Exists($path)){$prior[$rel]=$enc.GetString([IO.File]::ReadAllBytes($path))}
  if($mode -eq '1' -and ![IO.File]::Exists($bak) -and ![IO.File]::Exists($bak+'.added')){
   if($null -ne $prior[$rel]){[IO.File]::Copy($path,$bak)}
   else{$bak+='.added';[IO.File]::WriteAllText($bak,'Created by Stellaris Crisis AI Restoration')}
   $created+=$bak
  }
 }
 foreach($rel in $plan.Keys){
  if([string]::Equals($prior[$rel],$plan[$rel],[StringComparison]::Ordinal)){continue}
  Set-ScarFile (Join-Path $root $rel) $plan[$rel]
  $written+=$rel
 }
}catch{
 $failure=$_
 $rollbackFailed=$false
 foreach($rel in $written){
  try{Set-ScarFile (Join-Path $root $rel) $prior[$rel]}catch{$rollbackFailed=$true;Write-Warning "Could not restore $rel"}
 }
 if(!$rollbackFailed){foreach($file in $created){[IO.File]::Delete($file)}}
 throw $failure
}
if($mode -eq '2'){
 foreach($rel in $plan.Keys){
  $bak=Get-ScarBackup $rel
  [IO.File]::Delete($bak)
  [IO.File]::Delete($bak+'.added')
 }
 Write-Host 'Restored pre-installation files.'
}elseif($mode -eq '4'){
 Write-Host 'Locks disabled. Load each campaign, advance at least 35 days, save, exit, then run 2.'
}else{Write-Host 'Required blocks installed. Keep the BAT and CCC-010 backups.'}
