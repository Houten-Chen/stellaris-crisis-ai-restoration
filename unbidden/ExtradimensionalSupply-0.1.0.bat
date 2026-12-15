@echo off
setlocal DisableDelayedExpansion
set "EDSUP_FILE=%~f0"
set "EDSUP_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:EDSUP_FILE); & ([scriptblock]::Create($s.Substring($s.IndexOf('# EDSUP'+'-BEGIN'))))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "rc=%errorlevel%"
if "%~1"=="" pause
exit /b %rc%
# EDSUP-BEGIN
$root=[IO.Path]::GetDirectoryName($env:EDSUP_FILE)
$mode=$env:EDSUP_MODE
Write-Host 'Extradimensional Supply 0.1.0 | Experimental standalone patch for 4.6.2 | Changes checksum'
Write-Host 'Close Stellaris before changing scripts. Keep a separate save.'
Write-Host '1 Install    2 Restore files   Enter Quit'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2'){return}
$data=ConvertFrom-Json -InputObject @'
{
 "edits": [
  {
   "scope": 1267,
   "old": "country_event = { id = crisis.1266 days = 6 } random_country = { limit = { is_country_type = portal_holder } random_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed is_within_borders_of = root } save_event_target_as = dimensional_portal } } random_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed } save_event_target_as = dimensional_portal }",
   "new": "rox_locate_gate = { FACTION = root.owner }",
   "n": 1
  },
  {
   "scope": 1267,
   "old": "OR = { count_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed } count > 0 } any_country = { AND = { is_country_type = portal_holder count_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed is_within_borders_of = root.owner } count > 0 } } } }",
   "new": "rox_gate_alive = { FACTION = root.owner }",
   "n": 1
  },
  {
   "scope": 1266,
   "old": "set_location = { target = event_target:dimensional_portal distance = 5 angle = random }",
   "new": "if = {\n                            limit = { exists = event_target:rox_anchor }\n                            set_location = { target = event_target:rox_anchor distance = 5 angle = random }\n                        }\n                        else = {\n                            set_location = { target = event_target:dimensional_portal distance = 5 angle = random }\n                        }",
   "n": 3
  },
  {
   "scope": 1266,
   "old": "random_country = { limit = { is_country_type = portal_holder } random_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed is_within_borders_of = root } save_event_target_as = dimensional_portal } } random_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed } save_event_target_as = dimensional_portal }",
   "new": "rox_locate_gate = { FACTION = root }\n        set_timed_country_flag = { flag = rox_builder_delay days = 180 }\n        if = {\n            limit = {\n                event_target:dimensional_portal = {\n                    solar_system = {\n                        OR = {\n                            NOT = { exists = space_owner }\n                            AND = { exists = space_owner space_owner = { NOT = { is_same_value = root } } }\n                            NOT = { rox_wave_safe = { FACTION = root } }\n                        }\n                    }\n                }\n            }\n            random_controlled_ship = {\n                limit = {\n                    is_ship_size = starbase_exd\n                    solar_system = { rox_wave_safe = { FACTION = root } }\n                }\n                save_event_target_as = rox_anchor\n            }\n        }",
   "n": 1
  },
  {
   "scope": 1266,
   "old": "OR = { count_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed } count > 0 } any_country = { AND = { is_country_type = portal_holder count_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed is_within_borders_of = root } count > 0 } } } }",
   "new": "rox_wave_invader = yes\n        rox_gate_alive = { FACTION = root }\n        NOT = { has_country_flag = rox_builder_delay }",
   "n": 1
  },
  {
   "scope": 1265,
   "old": "",
   "new": "rox_locate_gate = { FACTION = root }\n        save_event_target_as = rox_cycle\n        owner_species = { save_event_target_as = extradimensional_species }\n        if = {\n            limit = { num_ships <= 2000 exists = event_target:dimensional_portal }\n            if = {\n                limit = { is_country_type = extradimensional }\n                save_event_target_as = extradimensionals\n                event_target:dimensional_portal = { fleet = { fleet_event = { id = roxwave.8 } } }\n            }\n            else_if = {\n                limit = { is_country_type = extradimensional_2 }\n                save_event_target_as = extradimensionals2\n                create_aberrant_fleet = yes\n                if = { limit = { is_difficulty >= 5 } create_aberrant_fleet = yes }\n            }\n            else_if = {\n                limit = { is_country_type = extradimensional_3 }\n                save_event_target_as = extradimensionals3\n                create_vehement_fleet = yes\n                if = { limit = { is_difficulty >= 5 } create_vehement_fleet = yes }\n            }\n        }\n        country_event = { id = crisis.1260 }",
   "n": 1
  },
  {
   "scope": 1265,
   "old": "OR = { count_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed } count > 0 } any_country = { AND = { is_country_type = portal_holder count_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed is_within_borders_of = root } count > 0 } } } }",
   "new": "rox_wave_invader = yes\n        rox_gate_alive = { FACTION = root }\n        OR = {\n            NOT = { has_country_flag = rox_supply }\n            exists = event_target:rox_cycle\n        }",
   "n": 1
  },
  {
   "scope": 1260,
   "old": "country_event = { id = crisis.1266 days = 6 }",
   "new": "remove_country_flag = rox_recover\n        save_event_target_as = rox_cycle\n        if = { limit = { has_country_flag = rox_supply } remove_country_flag = rox_supply }\n        set_timed_country_flag = { flag = rox_supply days = 1760 }",
   "n": 1
  },
  {
   "scope": 1260,
   "old": "OR = { count_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed } count > 0 } any_country = { is_country_type = portal_holder count_controlled_ship = { limit = { is_ship_size = dimensional_portal_ed is_within_borders_of = root } count > 0 } } }",
   "new": "rox_wave_invader = yes\n        rox_gate_alive = { FACTION = root }\n        OR = {\n            NOT = { has_country_flag = rox_supply }\n            exists = event_target:rox_cycle\n        }",
   "n": 1
  },
  {
   "scope": 0,
   "old": "event_target:extradimensional_trespassers = { country_event = { id = crisis.1260 days = 550 } }",
   "new": "event_target:extradimensional_trespassers = { set_timed_country_flag = { flag = rox_opening days = 565 } set_timed_country_flag = { flag = rox_supply days = 610 } save_event_target_as = rox_cycle  country_event = {\tid = crisis.1260 days = 550 } }",
   "n": 1
  },
  {
   "scope": 0,
   "old": "event_target:extradimensional_hunters = { country_event = { id = crisis.1260 days = 550 } }",
   "new": "event_target:extradimensional_hunters = { set_timed_country_flag = { flag = rox_opening days = 565 } set_timed_country_flag = { flag = rox_supply days = 610 } save_event_target_as = rox_cycle  country_event = { id = crisis.1260 days = 550 } }",
   "n": 1
  },
  {
   "scope": 0,
   "old": "event_target:extradimensionals = { country_event = { id = crisis.1260 days = 350 } }",
   "new": "event_target:extradimensionals = { set_timed_country_flag = { flag = rox_opening days = 365 } set_timed_country_flag = { flag = rox_supply days = 410 } save_event_target_as = rox_cycle  country_event = { id = crisis.1260 days = 350 } }",
   "n": 1
  }
 ],
 "extra": {
  "events/rox_wave.txt": "namespace = roxwave\n\nevent = {\n    id = roxwave.1\n    hide_window = yes\n    is_triggered_only = yes\n    immediate = {\n        every_country = {\n            limit = { rox_wave_invader = yes }\n            country_event = { id = roxwave.5 }\n        }\n    }\n}\n\ncountry_event = {\n    id = roxwave.5\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        rox_wave_invader = yes\n        rox_gate_alive = { FACTION = root }\n        NOT = { has_country_flag = rox_opening }\n    }\n    immediate = {\n        if = {\n            limit = {\n                NOT = { has_country_flag = rox_builder_delay }\n                count_controlled_ship = { limit = { is_ship_size = construction_ship_ed } count < 3 }\n            }\n            country_event = { id = crisis.1266 }\n        }\n        if = {\n            limit = {\n                NOR = { has_country_flag = rox_supply has_country_flag = rox_recover }\n                num_ships <= 2000\n            }\n            set_timed_country_flag = { flag = rox_recover days = 1760 }\n            # Delay table inserted from installed vanilla code.\n            %%TABLE%%\n        }\n    }\n}\ncountry_event = {\n    id = roxwave.9\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        has_country_flag = rox_recover\n        NOT = { has_country_flag = rox_supply }\n        rox_gate_alive = { FACTION = root }\n    }\n    immediate = {\n        remove_country_flag = rox_recover\n        country_event = { id = crisis.1265 }\n    }\n}\nfleet_event = {\n    id = roxwave.8\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { exists = event_target:extradimensionals }\n    immediate = {\n        create_unbidden_fleet = yes\n        if = { limit = { is_difficulty >= 5 } create_unbidden_fleet = yes }\n    }\n}\n",
  "common/on_actions/rox_wave.txt": "on_monthly_pulse = { events = { roxwave.1 } }\n",
  "common/scripted_triggers/rox_wave.txt": "rox_wave_invader = {\n    OR = {\n        is_country_type = extradimensional\n        is_country_type = extradimensional_2\n        is_country_type = extradimensional_3\n    }\n}\n# A protected portal retains its original faction flag through ownership changes.\nrox_gate_ship = {\n    is_ship_size = dimensional_portal_ed\n    OR = {\n        AND = { $FACTION$ = { is_country_type = extradimensional } has_ship_flag = unbidden_portal }\n        AND = { $FACTION$ = { is_country_type = extradimensional_2 } has_ship_flag = aberrant_portal }\n        AND = { $FACTION$ = { is_country_type = extradimensional_3 } has_ship_flag = vehement_portal }\n    }\n}\nrox_gate_alive = {\n    OR = {\n        any_controlled_ship = { is_ship_size = dimensional_portal_ed }\n        any_country = {\n            is_country_type = portal_holder\n            any_controlled_ship = { rox_gate_ship = { FACTION = $FACTION$ } }\n        }\n    }\n}\nrox_wave_safe = {\n    NOT = {\n        any_fleet_in_system = {\n            exists = owner\n            is_cloaked = no\n            owner = { is_hostile = $FACTION$ }\n        }\n    }\n}\n",
  "common/scripted_effects/rox_supply.txt": "\nrox_locate_gate = {\n    if = {\n        limit = { any_controlled_ship = { is_ship_size = dimensional_portal_ed } }\n        random_controlled_ship = {\n            limit = { is_ship_size = dimensional_portal_ed }\n            save_event_target_as = dimensional_portal\n        }\n    }\n    else = {\n        random_country = {\n            limit = {\n                is_country_type = portal_holder\n                any_controlled_ship = { rox_gate_ship = { FACTION = $FACTION$ } }\n            }\n            random_controlled_ship = {\n                limit = { rox_gate_ship = { FACTION = $FACTION$ } }\n                save_event_target_as = dimensional_portal\n            }\n        }\n    }\n}\n"
 }
}
'@
function Write-HoldFile($path,[byte[]]$bytes){
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 [IO.File]::WriteAllBytes($tmp,$bytes)
 if([IO.File]::Exists($path)){
  [IO.File]::Replace($tmp,$path,($tmp+'.old'))
  [IO.File]::Delete($tmp+'.old')
 }else{[IO.File]::Move($tmp,$path)}
}

$enc=[Text.Encoding]::GetEncoding(28591)
$files=[ordered]@{}
foreach($item in $data.extra.PSObject.Properties){$files[$item.Name]=[string]$item.Value}
$main='events/crisis_events_2.txt'
$files[$main]=''
function Get-CodeMask([string]$src){
 return [regex]::Replace($src,'#[^\r\n]*',{param($m) ' '*$m.Length})
}
function Get-BlockEnd([string]$mask,[int]$start){
 $depth=0
 for($i=$start;$i -lt $mask.Length;$i++){
  if($mask[$i] -eq '{'){$depth++}
  if($mask[$i] -eq '}'){$depth--;if(!$depth){return $i}}
 }
 throw 'Incomplete event block. No changes written.'
}
function Get-Scope([string]$mask,[int]$id){
 if(!$id){return @(0,$mask.Length)}
 $m=[regex]::Matches($mask,('(?m)^[ \t]*(?:ship|country)_event\s*=\s*\{\s*id\s*=\s*crisis\.'+$id+'\b(?!\s*(?:days\b|random\b|\}))'))
 if($m.Count -ne 1){throw "Expected one crisis.$id event."}
 $i=$m[0].Index
 $j=Get-BlockEnd $mask ($mask.IndexOf('{',$i))
 return @($i,($j-$i+1))
}
function Get-Pattern([string]$code){
 $parts=[regex]::Matches((Get-CodeMask $code),'[\w.:@-]+|>=|<=|\S')
 $tokens=foreach($part in $parts){[regex]::Escape($part.Value)}
 return '(?<![\w.])'+($tokens -join '\s*')+'(?![\w.])'
}
if($mode -eq '1'){
 $src=$enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $main)))
 $nl=if($src.Contains("`r`n")){"`r`n"}else{"`n"}
 # Match each target in its own event. Work in memory until all matches are resolved.
 foreach($edit in $data.edits){
  $mask=Get-CodeMask $src
  $i,$len=Get-Scope $mask $edit.scope
  $block=$mask.Substring($i,$len)
  $replacement=$edit.new.Replace("`n",$nl)
  $done=[regex]::Matches($block,(Get-Pattern $edit.new))
  if($done.Count -eq $edit.n){continue}
  if($edit.old){
   $hits=[regex]::Matches($block,(Get-Pattern $edit.old))
   if($hits.Count -ne $edit.n){throw "Missing or ambiguous target in group $($edit.scope). No files changed."}
   for($j=$hits.Count-1;$j -ge 0;$j--){
    $hit=$hits[$j]
    $src=$src.Remove(($i+$hit.Index),$hit.Length).Insert(($i+$hit.Index),$replacement)
   }
  }else{
   $head=[regex]::Match($block,'\bimmediate\s*=\s*\{\s*(?=random_country\s*=)')
   if(!$head.Success){throw 'Missing crisis.1265 dispatch block.'}
   $end=Get-BlockEnd $block ($block.IndexOf('{',$head.Index))
   $start=$head.Index+$head.Length
   $dispatch=$block.Substring($start,$end-$start)
   foreach($name in 'portal_holder','dimensional_portal','create_unbidden_fleet','create_aberrant_fleet','create_vehement_fleet','crisis.1260'){
    if(!$dispatch.Contains($name)){throw 'Incomplete crisis.1265 dispatch block.'}
   }
   $src=$src.Remove(($i+$start),($end-$start)).Insert(($i+$start),($replacement+$nl+"`t"))
  }
 }
 # Derive the recovery delays from the installed anchor table.
 $mask=Get-CodeMask $src
 $i,$len=Get-Scope $mask 1260
 $block=$mask.Substring($i,$len)
 $branches=[regex]::Matches($block,'\belse_if\s*=\s*\{\s*limit\s*=\s*\{\s*count_controlled_ship\s*=\s*\{\s*limit\s*=\s*\{\s*is_ship_size\s*=\s*starbase_exd\s*\}')
 if(!$branches.Count){throw 'Missing anchor schedule in crisis.1260.'}
 $table=foreach($branch in $branches){
  $end=Get-BlockEnd $block ($block.IndexOf('{',$branch.Index))
  $row=$block.Substring($branch.Index,$end-$branch.Index+1)
  if($row -notmatch 'id\s*=\s*crisis\.1265\b'){throw 'Missing anchor reinforcement callback.'}
  $row.Replace('crisis.1265','roxwave.9')
 }
 $schedule=([regex]'else_if').Replace(($table -join $nl),'if',1)
 $files['events/rox_wave.txt']=$files['events/rox_wave.txt'].Replace('%%TABLE%%',$schedule)
 $files[$main]=$src
}
foreach($rel in $files.Keys){
 $path=Join-Path $root $rel
 $bak=Join-Path $root ('EDSUP-010-'+$rel.Replace('/','-')+'.bak')
 if($mode -eq '2'){
  if([IO.File]::Exists($bak)){
   Write-HoldFile $path ([IO.File]::ReadAllBytes($bak))
   [IO.File]::Delete($bak)
  }elseif([IO.File]::Exists($bak+'.added')){
   [IO.File]::Delete($path)
   [IO.File]::Delete($bak+'.added')
  }
 }else{
  if(![IO.File]::Exists($bak) -and ![IO.File]::Exists($bak+'.added')){
   if([IO.File]::Exists($path)){[IO.File]::Copy($path,$bak)}
   else{[IO.File]::WriteAllText($bak+'.added','Added by Extradimensional Supply')}
  }
  Write-HoldFile $path ($enc.GetBytes($files[$rel]))
 }
}
switch($mode){
 '1'{Write-Host 'Installed. Keep this BAT and EDSUP-010 backups.'}
 '2'{Write-Host 'Restore complete.'}
}
