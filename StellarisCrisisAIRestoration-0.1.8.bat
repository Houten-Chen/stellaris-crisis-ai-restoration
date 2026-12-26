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

Write-Host 'Stellaris Crisis AI Restoration 0.1.8 | All nine modules | Windows 4.6.2'
Write-Host 'Close Stellaris. Keep a separate save. This changes the checksum.'
Write-Host '1 Install all   2 Restore files   3 Check only   4 Release fleet locks   Enter Quit'
Write-Host 'Before restore: run 4, load each affected campaign, advance 35 days, save and exit.'
if(!$mode){$mode=Read-Host 'Choice'}
if($mode -notin '1','2','3','4'){return}
$enc=[Text.Encoding]::GetEncoding(28591)
$plan=[ordered]@{}
$targets=@(
'events/cthub.txt',
'common/on_actions/cthub.txt',
'common/scripted_triggers/cthub.txt',
'events/psarmy.txt',
'common/on_actions/psarmy.txt',
'common/scripted_triggers/psarmy.txt',
'events/ctcensus.txt',
'common/on_actions/ctcensus.txt',
'events/pscensus.txt',
'common/on_actions/pscensus.txt',
'events/ctga.txt',
'common/on_actions/ctga.txt',
'common/scripted_triggers/ctga.txt',
'events/crisis_events_1.txt',
'events/crisis_events_2.txt',
'events/crisis_events_3.txt',
'events/lcr_starbase.txt',
'common/on_actions/lcr_starbase.txt',
'events/psc_colonies.txt',
'common/on_actions/psc_colonies.txt',
'events/pshold.txt',
'common/on_actions/pshold.txt',
'common/scripted_triggers/pshold.txt',
'events/ctgsiege.txt',
'common/on_actions/ctgsiege.txt',
'common/scripted_triggers/ctgsiege.txt',
'events/rox_wave.txt',
'common/on_actions/rox_wave.txt',
'common/scripted_triggers/rox_wave.txt',
'common/scripted_effects/rox_supply.txt',
'events/rox_siege.txt',
'common/on_actions/rox_siege.txt',
'common/scripted_triggers/rox_siege.txt',
'common/static_modifiers/rox_local_siege.txt'
)
function Get-ScarBackup($rel){Join-Path $root ('SCAR-010-'+$rel.Replace('/','-')+'.bak')}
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

# legacy-crises-common/LegacyCrisisStarbases-0.1.2.bat
& {
$mode='1'
$data=ConvertFrom-Json -InputObject @'
{
 "202": "        if = {\n            limit = {\n                is_planet_class = pc_infested\n                is_colony = yes\n                exists = owner\n                owner = { is_country_type = swarm }\n            }\n            solar_system = { save_event_target_as = starbase_system }\n            owner = { country_event = { id = lcrbase.5 } }\n        }",
 "265": "        solar_system = { save_event_target_as = starbase_system }\n        if = {\n            limit = { is_space_citadel = yes }\n            from.owner = { country_event = { id = lcrbase.1 days = 5 } }\n        }\n        else = {\n            solar_system = {\n                set_timed_star_flag = { flag = lcr_main_clearing days = 6 }\n                set_timed_star_flag = { flag = lcr_replace_orbitals days = 6 }\n            }\n            from.owner = { country_event = { id = crisis.266 days = 5 } }\n        }",
 "266": "        if = {\n            limit = { exists = event_target:starbase_system }\n            event_target:starbase_system = { remove_star_flag = lcr_main_clearing }\n            country_event = { id = lcrbase.1 }\n        }",
 "1011": "",
 "1320": "        solar_system = { save_event_target_as = starbase_system }\n        if = {\n            limit = { is_space_citadel = yes }\n            from.owner = { country_event = { id = lcrbase.1 days = 5 } }\n        }\n        else = {\n            solar_system = {\n                set_timed_star_flag = { flag = lcr_main_clearing days = 6 }\n                set_timed_star_flag = { flag = lcr_replace_orbitals days = 6 }\n            }\n            from.owner = { country_event = { id = crisis.1321 days = 5 } }\n        }",
 "1321": "        if = {\n            limit = { exists = event_target:starbase_system }\n            event_target:starbase_system = { remove_star_flag = lcr_main_clearing }\n            country_event = { id = lcrbase.1 }\n        }",
 "2044": "        if = {\n            limit = { is_colony = yes exists = owner owner = { is_same_value = event_target:contingency } }\n            solar_system = { save_event_target_as = starbase_system }\n            owner = { country_event = { id = lcrbase.5 } }\n        }",
 "2610": "        solar_system = { save_event_target_as = starbase_system }\n        if = {\n            limit = { is_space_citadel = yes }\n            from.owner = { country_event = { id = lcrbase.1 days = 5 } }\n        }\n        else = {\n            solar_system = {\n                set_timed_star_flag = { flag = lcr_main_clearing days = 6 }\n                set_timed_star_flag = { flag = lcr_replace_orbitals days = 6 }\n            }\n            from.owner = { country_event = { id = crisis.2611 days = 5 } }\n        }",
 "2611": "        if = {\n            limit = { exists = event_target:starbase_system }\n            event_target:starbase_system = { remove_star_flag = lcr_main_clearing }\n            country_event = { id = lcrbase.1 }\n        }",
 "before202": "        if = {\n            limit = { is_artificial = yes OR = { is_ringworld = yes is_planet_class = pc_habitat } }\n            solar_system = { save_event_target_as = starbase_system }\n            controller = { country_event = { id = lcrbase.1 days = 1 } }\n        }",
 "before1011": "        solar_system = { save_event_target_as = starbase_system }\n        from = { country_event = { id = lcrbase.1 days = 1 } }",
 "events": "namespace = lcrbase\n\n# Country scope. No fleet reference survives the handoff.\ncountry_event = {\n id = lcrbase.1\n hide_window = yes\n is_triggered_only = yes\n trigger = {\n  OR = {\n   is_country_type = swarm\n   is_country_type = ai_empire\n   is_country_type = extradimensional\n   is_country_type = extradimensional_2\n   is_country_type = extradimensional_3\n  }\n  exists = event_target:starbase_system\n  event_target:starbase_system = {\n   NOR = {\n    exists = starbase\n    # A pending destruction callback must respect the same rule in a colonized system.\n    AND = {\n     root = { OR = { is_country_type = swarm is_country_type = ai_empire } }\n     any_system_planet = { is_colony = yes exists = owner owner = { is_same_value = root } }\n     any_fleet_in_system = {\n      is_mobile = yes\n      exists = owner\n      owner = { is_hostile = root }\n     }\n    }\n    has_star_flag = lcr_main_clearing\n    has_star_flag = lcr_placing\n    has_star_flag = nomad_settling_in_progress\n    any_starbase_in_system = { is_space_citadel = yes }\n    any_ship_in_system = { is_space_citadel_ship_size = yes }\n    AND = { exists = space_owner space_owner = { NOT = { is_same_value = root } } }\n    any_system_planet = {\n     OR = {\n      is_under_colonization = yes\n      AND = { exists = owner owner = { NOT = { is_same_value = root } } }\n      AND = { is_colony = yes NOT = { exists = owner } }\n      AND = {\n       root = { is_country_type = swarm }\n       OR = {\n        AND = { is_planet_class = pc_infested OR = { is_colony = no NOT = { exists = owner } } }\n        AND = { is_colony = yes NOT = { is_planet_class = pc_infested } }\n       }\n      }\n     }\n    }\n   }\n  }\n }\n immediate = {\n  event_target:starbase_system = {\n   # Serialize duplicate notifications while the new station becomes visible.\n   set_timed_star_flag = { flag = lcr_placing days = 1 }\n   if = {\n    limit = { root = { is_country_type = swarm } }\n    create_starbase = { size = starbase_swarm owner = root }\n    if = {\n     limit = { NOT = { any_system_ambient_object = { has_ambient_object_flag = swarm_system_effect } } }\n     star = { create_ambient_object = { type = \"swarm_1\" location = this } }\n     last_created_ambient_object = {\n      set_ambient_object_flag = swarm_system_effect\n      set_location = { target = prev distance = 0 angle = random }\n     }\n    }\n   }\n   else_if = {\n    limit = { root = { is_country_type = ai_empire } }\n    create_starbase = { size = starbase_ai owner = root }\n    if = {\n     limit = { NOT = { any_system_ambient_object = { has_ambient_object_flag = contingency_system_effect } } }\n     star = { create_ambient_object = { type = \"contingency_1\" location = this } }\n     last_created_ambient_object = {\n      set_ambient_object_flag = contingency_system_effect\n      set_location = { target = prev distance = 0 angle = random }\n     }\n    }\n   }\n   else = {\n    create_starbase = { size = starbase_exd_0 owner = root }\n    root = { country_event = { id = lcrbase.4 days = 1 } }\n   }\n   if = {\n    limit = { has_star_flag = lcr_replace_orbitals }\n    every_system_planet = {\n     limit = { has_orbital_station = yes }\n     orbital_station = { dismantle = yes }\n    }\n    remove_star_flag = lcr_replace_orbitals\n   }\n  }\n }\n}\n\n# Fallback for builds that report a citadel kill as a ship kill.\ncountry_event = {\n id = lcrbase.3\n hide_window = yes\n is_triggered_only = yes\n trigger = {\n  OR = {\n   is_country_type = swarm\n   is_country_type = ai_empire\n   is_country_type = extradimensional\n   is_country_type = extradimensional_2\n   is_country_type = extradimensional_3\n  }\n  exists = fromfromfrom\n  fromfromfrom = { is_space_citadel_ship_size = yes exists = solar_system }\n }\n immediate = {\n  fromfromfrom = { solar_system = { save_event_target_as = starbase_system } }\n  country_event = { id = lcrbase.1 days = 5 }\n }\n}\n\n# Bind the vanilla anchor and visual events to the new station itself.\ncountry_event = {\n id = lcrbase.4\n hide_window = yes\n is_triggered_only = yes\n trigger = { exists = event_target:starbase_system }\n immediate = {\n  event_target:starbase_system = {\n   random_ship_in_system = {\n    limit = { is_ship_size = starbase_exd_0 owner = { is_same_value = root } }\n    ship_event = { id = crisis.1300 }\n    ship_event = { id = crisis.1310 }\n   }\n  }\n }\n}\n\n# Shared by completed conversions and the monthly check of existing colonies.\ncountry_event = {\n id = lcrbase.5\n hide_window = yes\n is_triggered_only = yes\n trigger = {\n  OR = { is_country_type = swarm is_country_type = ai_empire }\n  exists = event_target:starbase_system\n  event_target:starbase_system = {\n   any_system_planet = { is_colony = yes exists = owner owner = { is_same_value = root } }\n   OR = {\n    NOT = { exists = starbase }\n    AND = {\n     exists = starbase\n     starbase = {\n      exists = owner\n      owner = { NOT = { is_same_value = root } }\n     }\n    }\n   }\n   NOR = {\n    any_fleet_in_system = {\n     is_mobile = yes\n     exists = owner\n     owner = { is_hostile = root }\n    }\n    has_star_flag = lcr_main_clearing\n    has_star_flag = lcr_placing\n    has_star_flag = nomad_settling_in_progress\n    any_starbase_in_system = { is_space_citadel = yes }\n    any_ship_in_system = { is_space_citadel_ship_size = yes }\n    any_system_planet = {\n     OR = {\n      is_under_colonization = yes\n      AND = { exists = owner owner = { NOT = { is_same_value = root } } }\n      AND = { is_colony = yes NOT = { exists = owner } }\n      AND = {\n       root = { is_country_type = swarm }\n       OR = {\n        AND = { is_planet_class = pc_infested OR = { is_colony = no NOT = { exists = owner } } }\n        AND = { is_colony = yes NOT = { is_planet_class = pc_infested } }\n       }\n      }\n     }\n    }\n   }\n  }\n }\n immediate = {\n  event_target:starbase_system = {\n   if = {\n    limit = { exists = starbase }\n    starbase = { fleet = { destroy_fleet = this } }\n   }\n   # Serialize duplicate notifications while the new station becomes visible.\n   set_timed_star_flag = { flag = lcr_placing days = 1 }\n   if = {\n    limit = { root = { is_country_type = swarm } }\n    create_starbase = { size = starbase_swarm owner = root }\n    if = {\n     limit = { NOT = { any_system_ambient_object = { has_ambient_object_flag = swarm_system_effect } } }\n     star = { create_ambient_object = { type = \"swarm_1\" location = this } }\n     last_created_ambient_object = {\n      set_ambient_object_flag = swarm_system_effect\n      set_location = { target = prev distance = 0 angle = random }\n     }\n    }\n   }\n   else_if = {\n    limit = { root = { is_country_type = ai_empire } }\n    create_starbase = { size = starbase_ai owner = root }\n    if = {\n     limit = { NOT = { any_system_ambient_object = { has_ambient_object_flag = contingency_system_effect } } }\n     star = { create_ambient_object = { type = \"contingency_1\" location = this } }\n     last_created_ambient_object = {\n      set_ambient_object_flag = contingency_system_effect\n      set_location = { target = prev distance = 0 angle = random }\n     }\n    }\n   }\n  }\n }\n}\n\n# Vanilla action.90 runs on the global monthly pulse. Only visit crisis colonies.\nevent = {\n id = lcrbase.6\n hide_window = yes\n is_triggered_only = yes\n immediate = {\n  every_country = {\n   limit = { OR = { is_country_type = swarm is_country_type = ai_empire } }\n   every_owned_planet = {\n    limit = {\n     is_colony = yes\n     exists = solar_system\n     NOT = { AND = { exists = starbase starbase = { owner = { is_same_value = prevprev.owner } } } }\n    }\n    solar_system = { save_event_target_as = starbase_system }\n    owner = { country_event = { id = lcrbase.5 } }\n   }\n  }\n }\n}",
 "hooks": "on_ship_destroyed_perp = { events = { lcrbase.3 } }\non_monthly_pulse = { events = { lcrbase.6 } }",
 "old202": "        if = {\n            limit = {\n                is_planet_class = pc_infested\n                is_colony = yes\n                exists = owner\n                owner = { is_country_type = swarm }\n            }\n            solar_system = { save_event_target_as = starbase_system }\n            owner = { country_event = { id = lcrbase.1 days = 1 } }\n        }",
 "old2044": "        if = {\n            limit = { is_colony = yes exists = owner owner = { is_same_value = event_target:contingency } }\n            solar_system = { save_event_target_as = starbase_system }\n            owner = { country_event = { id = lcrbase.1 days = 1 } }\n        }"
}
'@
# Treat source bytes as single characters to preserve the original encoding.
$enc=[Text.Encoding]::GetEncoding(28591)
$lf=[string][char]10
$crlf=[string][char]13+$lf
$files=@('events/crisis_events_1.txt','events/crisis_events_2.txt','events/crisis_events_3.txt','events/lcr_starbase.txt','common/on_actions/lcr_starbase.txt')
function Get-LcrMask($s){
 return [regex]::Replace($s,'#[^\r\n]*|"(?:\\.|[^"\\])*"', [System.Text.RegularExpressions.MatchEvaluator]{param($m) ' '*$m.Length})
}
function Find-LcrEnd($s,$open){
 $depth=0
 foreach($tok in [regex]::Matches($s.Substring($open),'[{}]')){
  if($tok.Value -eq '{'){$depth++}
  if($tok.Value -eq '}'){$depth--;if(!$depth){return ($open+$tok.Index)}}
 }
 throw "$rel crisis.$id - unclosed script block."
}
function Get-LcrOne($s,$pattern,$label){
 $hits=[regex]::Matches($s,$pattern)
 if($label -eq 'event'){
  $hits=@(foreach($h in $hits){
   $pre=$s.Substring(0,$h.Index)
   if(([regex]::Matches($pre,'\{')).Count -eq ([regex]::Matches($pre,'\}')).Count){$h}
  })
 }
 if($hits.Count -ne 1){throw "$rel crisis.$id - expected one $label, found $($hits.Count). No files changed."}
 return $hits[0]
}
function Edit-LcrEvent($text,$id,$kind){
 $type=switch($kind){death{'starbase_event'} replacement{'country_event'} colony{'carrier_event'}}
 $masked=Get-LcrMask $text
 $hit=Get-LcrOne $masked ('(?m)^[ \t]*'+$type+'\s*=\s*\{[^{}]*?\bid\s*=\s*crisis\.'+$id+'(?![\w.])') 'event'
 $start=$hit.Index
 $end=Find-LcrEnd $masked ($masked.IndexOf('{',$start))
 $event=$masked.Substring($start,$end-$start+1)
 $imm=Get-LcrOne $event '\bimmediate\s*=\s*\{' 'immediate block'
 $open=$start+$imm.Index+$imm.Length-1
 $close=Find-LcrEnd $masked $open
 $head=$text.Substring($start,$open-$start+1)
 $body=$text.Substring($open+1,$close-$open-1)
 $b=$masked.Substring($open+1,$close-$open-1)
 $piece=$data."$id"
 $prefix=$data."before$id"
 $compact=$b -replace '\s',''
 $patched=(!$piece -or $compact.Contains(($piece -replace '\s',''))) -and (!$prefix -or $compact.Contains(($prefix -replace '\s','')))
 if($patched -and $b -notmatch '\bcreate_starbase\s*='){return $text}
 # Upgrade only the prior completion callback. Preserve the artificial-world branch.
 if(($id -eq 202 -or $id -eq 2044) -and $b -notmatch '\bcreate_starbase\s*='){
  $old=$data."old$id"
  $pattern=([regex]::Split($old.Trim(),'\s+') | ForEach-Object {[regex]::Escape($_)}) -join '\s*'
  $prior=Get-LcrOne $b $pattern '0.1.2 completion callback'
  $call=Get-LcrOne $prior.Value '\bid\s*=\s*lcrbase\.1\s+days\s*=\s*1\b' 'delayed callback'
  return $text.Remove($open+1+$prior.Index+$call.Index,$call.Length).Insert($open+1+$prior.Index+$call.Index,'id = lcrbase.5')
 }
 if($kind -eq 'death'){
  $not=Get-LcrOne ($event.Substring(0,$head.Length)) '(?m)^[ \t]*NOT\s*=\s*\{\s*solar_system\s*=\s*\{\s*any_system_planet\s*=\s*\{\s*is_colony\s*=\s*yes\s*\}\s*\}\s*\}[ \t]*\n?' 'empty-system gate'
  $head=$head.Remove($not.Index,$not.Length)
  $handoff=Get-LcrOne $b ('(?m)^[ \t]*solar_system\s*=\s*\{\s*save_event_target_as\s*=\s*starbase_system\s*\}\s*from\.owner\s*=\s*\{\s*country_event\s*=\s*\{\s*id\s*=\s*crisis\.'+($id+1)+'\s*days\s*=\s*5\s*\}\s*\}') 'five-day handoff'
  $body=$body.Remove($handoff.Index,$handoff.Length).Insert($handoff.Index,$piece)
 }elseif($kind -eq 'replacement'){
  $first=Get-LcrOne $b '(?m)^[ \t]*if\s*=\s*\{\s*limit\s*=\s*\{\s*exists\s*=\s*event_target:starbase_system' 'replacement branch'
  $last=Find-LcrEnd $b ($b.IndexOf('{',$first.Index))
  $null=Get-LcrOne ($b.Substring($first.Index,$last-$first.Index+1)) '\bcreate_starbase\s*=\s*\{' 'station creation'
  $retry=Get-LcrOne ($b.Substring($last+1)) '^\s*else_if\s*=\s*\{' 'retry branch'
  $stop=Find-LcrEnd $b ($last+$retry.Length)
  $null=Get-LcrOne ($b.Substring($last+1,$stop-$last)) ('\bid\s*=\s*crisis\.'+$id+'\s+days\s*=\s*30\b') '30-day retry'
  $body=$body.Remove($first.Index,$stop-$first.Index+1).Insert($first.Index,$piece)
 }else{
  $site=Get-LcrOne $b '(?m)^[ \t]*solar_system\s*=\s*\{\s*if\s*=\s*\{\s*limit\s*=\s*\{\s*NOR\s*=\s*\{\s*exists\s*=\s*starbase\b' 'colony construction block'
  $end=Find-LcrEnd $b ($b.IndexOf('{',$site.Index))
  $null=Get-LcrOne ($b.Substring($site.Index,$end-$site.Index+1)) '\bcreate_starbase\s*=\s*\{' 'station creation'
  $n=$end-$site.Index+1
  if(!$piece -and $body[$end+1] -eq [char]10){$n++}
  $body=$body.Remove($site.Index,$n).Insert($site.Index,[string]$piece)
  if($prefix){$body=$lf+$prefix+$body}
 }
 return $text.Substring(0,$start)+$head+$body+$text.Substring($close)
}
$out=[ordered]@{}
foreach($rel in $files[0..2]){
 $text=$enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $rel)))
 $windows=$text.Contains($crlf)
 $text=$text.Replace($crlf,$lf)
 switch($rel){
  'events/crisis_events_1.txt' {$a=265;$b=266;$c=202}
  'events/crisis_events_2.txt' {$a=1320;$b=1321;$c=1011}
  'events/crisis_events_3.txt' {$a=2610;$b=2611;$c=2044}
 }
 $text=Edit-LcrEvent $text $a 'death'
 $text=Edit-LcrEvent $text $b 'replacement'
 $text=Edit-LcrEvent $text $c 'colony'
 if($windows){$text=$text.Replace($lf,$crlf)}
 $out[$rel]=$text
}
$out[$files[3]]=$data.events+$lf
$out[$files[4]]=$data.hooks+$lf
foreach($rel in $files){$plan[$rel]=$out[$rel]}
}

# prethoryn-scourge/PrethorynColonies-0.1.0.bat
& {
$mode='1'
$enc=[Text.Encoding]::GetEncoding(28591)
$lf=[string][char]10
$crlf=[string][char]13+$lf
$files=@('events/crisis_events_1.txt','events/psc_colonies.txt','common/on_actions/psc_colonies.txt')
function Get-PscMask($s){
 return [regex]::Replace($s,'#[^\r\n]*|"(?:\\.|[^"\\])*"', [System.Text.RegularExpressions.MatchEvaluator]{param($m) ' '*$m.Length})
}
function Find-PscEnd($s,$open){
 $depth=0
 foreach($tok in [regex]::Matches($s.Substring($open),'[{}]')){
  if($tok.Value -eq '{'){$depth++}
  if($tok.Value -eq '}'){$depth--;if(!$depth){return ($open+$tok.Index)}}
 }
 throw "$rel crisis.$id - unclosed script block."
}
function Get-PscOne($s,$pattern,$label){
 $hits=[regex]::Matches($s,$pattern)
 if($label -eq 'event'){
  $hits=@(foreach($h in $hits){
   $pre=$s.Substring(0,$h.Index)
   if(([regex]::Matches($pre,'\{')).Count -eq ([regex]::Matches($pre,'\}')).Count){$h}
  })
 }
 if($hits.Count -ne 1){throw "$rel crisis.$id - expected one $label, found $($hits.Count). No files changed."}
 return $hits[0]
}
$rel=$files[0]
$id=202
$src=$plan[$rel]
$windows=$src.Contains($crlf)
$text=$src.Replace($crlf,$lf)
$masked=Get-PscMask $text
$hit=Get-PscOne $masked '(?m)^[ \t]*carrier_event\s*=\s*\{[^{}]*?\bid\s*=\s*crisis\.202(?![\w.])' 'event'
$end=Find-PscEnd $masked ($masked.IndexOf('{',$hit.Index))
$event=$masked.Substring($hit.Index,$end-$hit.Index+1)
$imm=Get-PscOne $event '\bimmediate\s*=\s*\{' 'immediate block'
$start=$hit.Index+$imm.Index+$imm.Length
$stop=Find-PscEnd $masked ($start-1)
$b=$masked.Substring($start,$stop-$start)
$body=$text.Substring($start,$stop-$start)
$done=$b -match '\bid\s*=\s*pscolony\.4\b'
$scope=if($done){'controller'}else{'from'}
$target=Get-PscOne $b ('(?i)\b'+$scope+'\s*=\s*\{\s*save_event_target_as\s*=\s*swarm\s*\}') 'invader target'
$pc=Get-PscOne $b '\bif\s*=\s*\{\s*limit\s*=\s*\{\s*is_artificial\s*=\s*no\s*\}\s*change_pc\s*=\s*pc_infested\b' 'natural world conversion'
$branchEnd=Find-PscEnd $b ($b.IndexOf('{',$pc.Index))
$tail=$b.Substring($pc.Index+$pc.Length,$branchEnd-$pc.Index-$pc.Length)
if($done){
 $null=Get-PscOne $tail '^\s*set_timed_planet_flag\s*=\s*\{\s*flag\s*=\s*psc_converting\s*days\s*=\s*6\s*\}\s*carrier_event\s*=\s*\{\s*id\s*=\s*pscolony\.4\s*days\s*=\s*3\s*\}\s*$' 'delayed assignment'
 $null=Get-PscOne $b 'limit\s*=\s*\{\s*NOT\s*=\s*\{\s*has_planet_flag\s*=\s*psc_converting\s*\}\s*\}' 'construction guard'
}else{
 $assign=Get-PscOne $tail 'set_owner\s*=\s*event_target:swarm\s*carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.215\s*\}' 'ownership and recount'
}
# Reuse the installed construction path without shipping a copy of the game file.
$vanilla='\bsolar_system\s*=\s*\{\s*if\s*=\s*\{\s*limit\s*=\s*\{\s*NOR\s*=\s*\{\s*exists\s*=\s*starbase\b'
$common='\bif\s*=\s*\{\s*limit\s*=\s*\{\s*is_planet_class\s*=\s*pc_infested\s*is_colony\s*=\s*yes\s*exists\s*=\s*owner\s*owner\s*=\s*\{\s*is_country_type\s*=\s*swarm\s*\}'
$site=Get-PscOne $b ('(?:'+$vanilla+'|'+$common+')') 'construction block'
$last=Find-PscEnd $b ($b.IndexOf('{',$site.Index))
$len=$last-$site.Index+1
$block=$b.Substring($site.Index,$len)
if($site.Value -match $vanilla){
 $null=Get-PscOne $block '\bcreate_starbase\s*=\s*\{\s*size\s*=\s*starbase_swarm\s*owner\s*=\s*event_target:swarm\s*\}' 'Scourge starbase'
}else{
 $null=Get-PscOne $block '\bsave_event_target_as\s*=\s*starbase_system\b' 'system target'
 $null=Get-PscOne $block '\bcountry_event\s*=\s*\{\s*id\s*=\s*lcrbase\.(?:5|1\s+days\s*=\s*1)\s*\}' 'shared construction callback'
}
$station=$body.Substring($site.Index,$len)
if(!$done){
 $guard='if = { limit = { NOT = { has_planet_flag = psc_converting } }'+$lf+'            '+$station+$lf+'        }'
 $body=$body.Remove($site.Index,$len).Insert($site.Index,$guard)
 $pos=$pc.Index+$pc.Length+$assign.Index
 $delay='set_timed_planet_flag = { flag = psc_converting days = 6 }'+$lf+'            carrier_event = { id = pscolony.4 days = 3 }'
 $body=$body.Remove($pos,$assign.Length).Insert($pos,$delay)
 $body=$body.Remove($target.Index,$target.Length).Insert($target.Index,'controller = { save_event_target_as = swarm }')
 $text=$text.Substring(0,$start)+$body+$text.Substring($stop)
}
if($windows){$text=$text.Replace($lf,$crlf)}
$hooks='on_colony_destroyed = { events = { pscolony.1 } }'+$lf+'on_pop_purged = { events = { pscolony.2 } }'+$lf
$events=@'
namespace = pscolony

# The outgoing owner and occupying controller still exist at this point.
carrier_event = {
 id = pscolony.1
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  pop_amount = 0
  exists = controller
  controller = { is_country_type = swarm }
  exists = owner
  owner = { NOT = { is_country_type = swarm } }
  is_artificial = no
  NOR = {
   is_planet_class = pc_infested
   has_planet_flag = psc_pending
   has_planet_flag = psc_converting
  }
 }
 immediate = {
  controller = { save_event_target_as = psc_invader }
  set_timed_planet_flag = { flag = psc_pending days = 3 }
  carrier_event = { id = pscolony.3 days = 1 }
 }
}

# A colony loss by itself never authorizes conversion.
carrier_event = {
 id = pscolony.2
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  has_planet_flag = psc_pending
  pop_amount = 0
 }
 immediate = {
  set_timed_planet_flag = { flag = psc_purged days = 3 }
 }
}

carrier_event = {
 id = pscolony.3
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = {
    has_planet_flag = psc_pending
    has_planet_flag = psc_purged
    exists = event_target:psc_invader
    event_target:psc_invader = { is_country_type = swarm }
    pop_amount = 0
    is_colony = no
    is_under_colonization = no
    is_artificial = no
    colonizable_planet = yes
    NOR = {
     exists = owner
     exists = controller
     is_planet_class = pc_infested
     has_planet_flag = psc_converting
    }
   }
   event_target:psc_invader = { save_event_target_as = swarm }
   change_pc = pc_infested
   set_timed_planet_flag = { flag = psc_converting days = 6 }
   carrier_event = { id = pscolony.4 days = 3 }
  }
  remove_planet_flag = psc_pending
  remove_planet_flag = psc_purged
 }
}

# Both paths finish here after the original colony has been cleared.
carrier_event = {
 id = pscolony.4
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  has_planet_flag = psc_converting
  is_planet_class = pc_infested
  is_under_colonization = no
  exists = event_target:swarm
  event_target:swarm = { is_country_type = swarm }
  OR = { NOT = { exists = owner } owner = { is_same_value = event_target:swarm } }
  OR = { NOT = { exists = controller } controller = { is_same_value = event_target:swarm } }
 }
 immediate = {
  remove_planet_flag = psc_converting
  if = {
   limit = { NOT = { exists = owner } }
   set_owner = event_target:swarm
  }
  if = {
   limit = {
    is_colony = yes
    exists = owner
    owner = { is_same_value = event_target:swarm }
   }
   carrier_event = { id = crisis.215 }
   @STATION@
  }
 }
}
'@
$events=$events.Replace($crlf,$lf).Replace('@STATION@',$station)+$lf
$out=@($text,$events,$hooks)
for($i=0;$i -lt $files.Count;$i++){$plan[$files[$i]]=$out[$i]}
}

# prethoryn-scourge/PrethorynFleetHold-0.1.4.bat
& {
$files=[ordered]@{
 'events/pshold.txt'=@'
namespace = pshold

# Discovery only. The recurring timer belongs exclusively to pshold.2.
fleet_event = {
 id = pshold.1
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = pshold_watch }
  NOT = { has_fleet_flag = pshold_cleanup }
  OR = {
   has_fleet_flag = pshold_active
   AND = { pshold_enabled = yes pshold_line = yes pshold_local = yes }
  }
 }
 immediate = { fleet_event = { id = pshold.2 } }
}

fleet_event = {
 id = pshold.2
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  remove_fleet_flag = pshold_watch
  # Undo legacy premature locks before testing is_disabled.
  fleet_event = { id = pshold.12 }
  if = {
   limit = {
    OR = {
     has_fleet_flag = pshold_active
     AND = { pshold_enabled = yes pshold_line = yes pshold_local = yes }
    }
   }
   set_timed_fleet_flag = { flag = pshold_watch days = 8 }
   fleet_event = { id = pshold.2 days = 3 }
   if = {
    limit = { is_in_combat = yes }
    # Keep the assignment, but never clear orders during combat.
    remove_fleet_flag = pshold_course
   }
   else_if = {
    limit = { NOT = { AND = { pshold_enabled = yes pshold_line = yes pshold_local = yes } } }
    fleet_event = { id = pshold.4 }
   }
   else_if = {
    limit = { pshold_space_targets = yes }
    # Hand space combat back to the engine before any colony approach.
    if = { limit = { has_fleet_flag = pshold_active } fleet_event = { id = pshold.3 } }
    set_fleet_stance = aggressive
   }
   else_if = {
    limit = {
     NOT = { has_fleet_flag = pshold_cleanup }
     OR = { is_disabled = no has_fleet_flag = pshold_bombard_lock has_fleet_flag = pshold_wait_lock }
    }
    fleet_event = { id = pshold.13 }
   }
  }
 }
}

# Guard callbacks before removing a route; never interfere with a live battle.
fleet_event = {
 id = pshold.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { is_in_combat = no }
 immediate = {
  set_timed_fleet_flag = { flag = pshold_cleanup days = 2 }
  if = { limit = { has_fleet_flag = pshold_active } set_event_locked = no }
  remove_fleet_flag = pshold_wait_lock
  remove_fleet_flag = pshold_bombard_lock
  remove_fleet_flag = pshold_passive
  remove_fleet_flag = pshold_course
  remove_fleet_flag = pshold_active
  remove_fleet_flag = pshold_waiting
  remove_fleet_flag = pshold_sieging
  remove_fleet_flag = pshold_managed
  clear_orders = yes
  clear_fleet_actions = this
  remove_auto_move_target = yes
  if = {
   limit = { exists = solar_system }
   solar_system = {
    every_system_planet = {
     limit = { OR = { has_planet_flag = pshold_pin@root has_planet_flag = pshold_goal@root } }
     remove_planet_flag = pshold_pin@root
     remove_planet_flag = pshold_goal@root
    }
   }
  }
  if = { limit = { exists = owner owner = { is_country_type = swarm } } set_fleet_stance = aggressive }
 }
}

fleet_event = {
 id = pshold.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_fleet_flag = pshold_active }
 immediate = { fleet_event = { id = pshold.3 } }
}

event = {
 id = pshold.5
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  every_country = {
   limit = { is_country_type = swarm }
   every_owned_fleet = {
    limit = { is_ship_class = shipclass_military is_mobile = yes }
    fleet_event = { id = pshold.1 }
   }
  }
 }
}

# Migrate existing assignments and release an orbit lock when bombardment ends.
# No orders are cleared here, including during a combat interruption.
fleet_event = {
 id = pshold.12
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = { has_fleet_flag = pshold_active NOT = { has_fleet_flag = pshold_managed } }
   set_event_locked = no
   set_fleet_flag = pshold_managed
   remove_fleet_flag = pshold_course
   set_fleet_stance = aggressive
  }
  if = {
   limit = {
    has_fleet_flag = pshold_bombard_lock
    OR = { pshold_enabled = no pshold_line = no pshold_bombing = no pshold_space_targets = yes is_in_combat = yes }
   }
   set_event_locked = no
   remove_fleet_flag = pshold_bombard_lock
   remove_fleet_flag = pshold_course
  }
  if = {
   limit = {
    has_fleet_flag = pshold_passive
    OR = { pshold_enabled = no pshold_line = no AND = { pshold_orbit = no pshold_wait_here = no } pshold_space_targets = yes is_in_combat = yes }
   }
   remove_fleet_flag = pshold_passive
   set_fleet_stance = aggressive
  }
  if = {
   limit = {
    has_fleet_flag = pshold_wait_lock
    OR = {
     pshold_enabled = no pshold_line = no pshold_wait_here = no
     pshold_wait_allowed = no pshold_space_targets = yes is_in_combat = yes
    }
   }
   set_event_locked = no
   remove_fleet_flag = pshold_wait_lock
   remove_fleet_flag = pshold_course
   remove_fleet_flag = pshold_passive
   set_fleet_stance = aggressive
  }

 }
}

fleet_event = {
 id = pshold.7
 hide_window = yes
 is_triggered_only = yes
 trigger = { is_in_combat = no pshold_line = yes pshold_space_targets = no }
 immediate = {
  if = { limit = { has_fleet_flag = pshold_waiting } fleet_event = { id = pshold.3 } }
  if = {
   limit = {
    exists = event_target:pshold_target
    event_target:pshold_target = {
     pshold_colony = yes
     solar_system = { is_same_value = root.solar_system }
    }
   }
   if = {
    limit = { event_target:pshold_target = { any_fleet_in_orbit = { is_same_value = root } } }
    # Retain a real orbit intact; changing stance does not clear its actions.
    set_fleet_flag = pshold_sieging
    set_fleet_flag = pshold_active
    set_fleet_flag = pshold_managed
    remove_fleet_flag = pshold_course
    solar_system = {
     every_system_planet = {
      limit = { has_planet_flag = pshold_pin@root NOT = { is_same_value = event_target:pshold_target } }
      remove_planet_flag = pshold_pin@root
     }
    }
    event_target:pshold_target = { set_timed_planet_flag = { flag = pshold_pin@root days = 90 } }
    set_fleet_bombardment_stance = armageddon
    fleet_event = { id = pshold.8 }
   }
   else_if = {
    limit = {
     has_fleet_flag = pshold_managed
     has_fleet_flag = pshold_course
     event_target:pshold_target = { has_planet_flag = pshold_pin@root }
     OR = { has_fleet_order = move_to_system_point_order has_fleet_order = orbit_planet_order }
    }
    # A route flag alone is not proof that its movement order still exists.
    event_target:pshold_target = { set_timed_planet_flag = { flag = pshold_pin@root days = 90 } }
   }
   else = {
    fleet_event = { id = pshold.3 }
    event_target:pshold_target = { set_timed_planet_flag = { flag = pshold_pin@root days = 90 } }
    set_fleet_flag = pshold_sieging
    set_fleet_flag = pshold_active
    set_fleet_flag = pshold_managed
    set_timed_fleet_flag = { flag = pshold_course days = 30 }
    set_fleet_bombardment_stance = armageddon
    queue_actions = { move_to = event_target:pshold_target orbit_planet = event_target:pshold_target }
   }
  }
  else = { fleet_event = { id = pshold.4 } }
 }
}

# A queued orbit does not qualify. Apply the lock only to actual bombardment.
fleet_event = {
 id = pshold.8
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  pshold_enabled = yes
  pshold_line = yes
  pshold_space_targets = no
  pshold_orbit = yes
  is_in_combat = no
  OR = { is_disabled = no has_fleet_flag = pshold_bombard_lock has_fleet_flag = pshold_wait_lock }
 }
 immediate = {
  if = {
   limit = { NOT = { has_fleet_flag = pshold_passive } }
   set_fleet_stance = passive
   set_fleet_flag = pshold_passive
  }
  if = {
   limit = { pshold_bombing = yes NOT = { has_fleet_flag = pshold_bombard_lock } }
   set_fleet_flag = pshold_bombard_lock
   set_event_locked = yes
  }
 }
}

# Orbit hooks update state without starting another recurring timer.
fleet_event = {
 id = pshold.9
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = pshold_cleanup }
  OR = { has_fleet_flag = pshold_active AND = { pshold_enabled = yes pshold_line = yes } }
 }
 immediate = {
  fleet_event = { id = pshold.12 }
  fleet_event = { id = pshold.1 }
  fleet_event = { id = pshold.13 }
 }
}





fleet_event = {
 id = pshold.13
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  pshold_enabled = yes pshold_line = yes pshold_local = yes
  pshold_space_targets = no is_in_combat = no
  NOT = { has_fleet_flag = pshold_cleanup }
  OR = { is_disabled = no has_fleet_flag = pshold_bombard_lock has_fleet_flag = pshold_wait_lock }
 }
 immediate = {
  solar_system = { save_event_target_as = pshold_here }
    if = {
     limit = { solar_system = { any_system_planet = { pshold_colony = yes has_ground_combat = yes } } }
     fleet_event = { id = pshold.6 }
    }
    else_if = {
     limit = { pshold_near = yes }
     if = {
      limit = { solar_system = { any_system_planet = { pshold_strong = yes } } }
      solar_system = {
       ordered_system_planet = {
        limit = { pshold_strong = yes }
        order_by = trigger:planet_garrison_strength
        inverse = yes
        position = 0
        save_event_target_as = pshold_target
       }
      }
      if = {
       limit = { has_fleet_flag = pshold_sieging NOT = { has_fleet_flag = pshold_waiting } }
       event_target:pshold_target = {
        set_variable = { which = pshold_low value = trigger:planet_garrison_strength }
        solar_system = {
         every_system_planet = {
          limit = { has_planet_flag = pshold_pin@root pshold_colony = yes }
          set_variable = { which = pshold_compare value = prevprev.pshold_low }
          if = {
           limit = { check_variable = { which = pshold_compare value = trigger:planet_garrison_strength } }
           save_event_target_as = pshold_target
          }
          clear_variable = pshold_compare
         }
        }
        clear_variable = pshold_low
       }
      }
      fleet_event = { id = pshold.7 }
     }
     else = { fleet_event = { id = pshold.6 } }
    }
    else = {
     # Unsupported siege. Retain the destination even during a slow approach.
     if = {
      limit = {
       has_fleet_flag = pshold_sieging
       solar_system = { any_system_planet = { pshold_colony = yes has_planet_flag = pshold_pin@root } }
      }
      solar_system = {
       every_system_planet = {
        limit = { pshold_colony = yes has_planet_flag = pshold_pin@root }
        save_event_target_as = pshold_target
       }
      }
     }
     else = {
      solar_system = {
       random_system_planet = {
        limit = { pshold_colony = yes }
        save_event_target_as = pshold_target
       }
      }
     }
     fleet_event = { id = pshold.7 }
    }
 }
}
fleet_event = {
 id = pshold.6
 hide_window = yes
 is_triggered_only = yes
 trigger = { pshold_line = yes pshold_space_targets = no is_in_combat = no }
 immediate = {
  if = { limit = { has_fleet_flag = pshold_sieging } fleet_event = { id = pshold.3 } }
  solar_system = { star = { save_event_target_as = pshold_sun } }
  if = {
   limit = { exists = event_target:pshold_sun }
   if = {
    limit = { pshold_wait_here = yes }
    set_fleet_flag = pshold_active
    set_fleet_flag = pshold_managed
    set_fleet_flag = pshold_waiting
    remove_fleet_flag = pshold_course
    set_fleet_flag = pshold_passive
    set_fleet_stance = passive
    set_fleet_flag = pshold_wait_lock
    set_event_locked = yes
   }
   else_if = {
    limit = {
     has_fleet_flag = pshold_waiting has_fleet_flag = pshold_managed has_fleet_flag = pshold_course
     OR = { has_fleet_order = move_to_system_point_order has_fleet_order = orbit_planet_order }
    }
    # A long flight keeps its working route; waiting never locks a moving fleet.
   }
   else = {
    fleet_event = { id = pshold.3 }
    set_fleet_flag = pshold_active
    set_fleet_flag = pshold_managed
    set_fleet_flag = pshold_waiting
    set_timed_fleet_flag = { flag = pshold_course days = 30 }
    queue_actions = { move_to = event_target:pshold_sun orbit_planet = event_target:pshold_sun }
   }
  }
  else = { fleet_event = { id = pshold.4 } }
 }
}
'@
 'common/on_actions/pshold.txt'=@'
on_entering_system_fleet = { events = { pshold.1 } }
on_fleet_exit_battle = { events = { pshold.1 } }
on_monthly_pulse = { events = { pshold.5 } }
on_fleet_enter_orbit = { events = { pshold.9 } }
on_fleet_leave_orbit = { events = { pshold.9 } }
'@
 'common/scripted_triggers/pshold.txt'=@'
# All checks below are evaluated from a military fleet event.
pshold_enabled = { always = yes }
pshold_line = {
 exists = owner
 exists = controller
 owner = { is_country_type = swarm }
 controller = { is_same_value = root.owner }
 is_mobile = yes
 is_ship_class = shipclass_military
 exists = solar_system
}
pshold_colony = {
 is_colony = yes
 exists = owner
 exists = controller
 owner = {
  NOR = { is_same_value = root.owner is_country_type = primitive }
 }
 controller = { NOT = { is_same_value = root.owner } }
 NOT = { has_planet_flag = exile_planet }
}
pshold_local = {
 solar_system = { any_system_planet = { pshold_colony = yes } }
}

# Actual local orbit and bombardment, never just a queued action or a route flag.
pshold_orbit = {
 exists = solar_system
 solar_system = {
  any_system_planet = {
   pshold_colony = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}
pshold_bombing = {
 exists = solar_system
 solar_system = {
  any_system_planet = {
   pshold_colony = yes
   has_orbital_bombardment = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}

# Fleet scope. Every visible hostile space fleet counts, including transports.
pshold_space_targets = {
 exists = solar_system
 solar_system = {
  OR = {
   any_fleet_in_system = { exists = owner is_cloaked = no owner = { is_hostile = root.owner } }
   any_starbase_in_system = { exists = owner owner = { is_hostile = root.owner } }
  }
 }
}

pshold_strong = {
 pshold_colony = yes
 planet_garrison_strength > 200
}

pshold_near = {
 owner = {
  any_controlled_fleet = {
   is_ship_class = shipclass_transport
   is_mobile = yes
   exists = solar_system
   solar_system = {
    OR = {
     is_same_value = root.solar_system
     distance = {
      source = root.solar_system
      use_bypasses = no
      min_jumps = 1
      max_jumps = 3
     }
    }
   }
  }
 }
}

pshold_wait_here = {
 exists = solar_system
 solar_system = { star = { any_fleet_in_orbit = { is_same_value = root } } }
}
pshold_wait_allowed = {
 pshold_local = yes
 OR = {
  solar_system = { any_system_planet = { pshold_colony = yes has_ground_combat = yes } }
  AND = { pshold_near = yes solar_system = { NOT = { any_system_planet = { pshold_strong = yes } } } }
 }
}
'@
 'events/psarmy.txt'=@'
namespace = psarmy

event = {
 id = psarmy.1
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  every_country = {
   limit = { is_country_type = swarm }
   every_owned_fleet = {
    limit = { is_ship_class = shipclass_transport }
    fleet_event = { id = psarmy.2 }
    fleet_event = { id = psarmy.4 }
   }
  }
 }
}
fleet_event = {
 id = psarmy.2
 hide_window = yes
 is_triggered_only = yes
 trigger = { psarmy_transport = yes NOT = { has_fleet_flag = psarmy_watch } }
 immediate = { fleet_event = { id = psarmy.3 } }
}
fleet_event = {
 id = psarmy.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { psarmy_transport = yes }
 immediate = {
  remove_fleet_flag = psarmy_watch
  set_timed_fleet_flag = { flag = psarmy_watch days = 3 }
  if = {
   limit = { is_in_combat = no is_disabled = no }
   if = {
    limit = { has_fleet_order = merge_fleet_order }
    clear_orders = yes
    clear_fleet_actions = this
    remove_auto_move_target = yes
    remove_fleet_flag = psarmy_following
    remove_fleet_flag = psarmy_landing
   }
   # Retire old danger bookkeeping; never request evasive or passive stance.
   remove_fleet_flag = psarmy_danger
   if = {
    limit = { solar_system = { any_system_planet = { psarmy_colony = yes } } }
    if = {
     limit = { NOT = { has_fleet_flag = psarmy_landing } }
     remove_auto_move_target = yes
     if = {
      limit = { NOT = { has_fleet_order = land_armies_order } }
      clear_orders = yes
      clear_fleet_actions = this
     }
     set_fleet_flag = psarmy_landing
    }
   }
   else = { remove_fleet_flag = psarmy_landing }
   set_fleet_stance = aggressive
  }
  fleet_event = { id = psarmy.3 days = 1 }
 }
}

# Monthly: release only with local military support and an enemy colony; follow remotely if no local military fleet exists.
fleet_event = {
 id = psarmy.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { psarmy_transport = yes is_in_combat = no is_disabled = no }
 immediate = {
  if = {
   limit = { solar_system = { any_fleet_in_system = { psarmy_escort = yes } } }
   # Local escorts alone must not cancel travel or follow orders.
   if = {
    limit = { solar_system = { any_system_planet = { psarmy_colony = yes } } }
    clear_orders = yes
    clear_fleet_actions = this
    remove_auto_move_target = yes
    remove_fleet_flag = psarmy_following
    # Avoid another clear by the daily colony-entry handler.
    set_fleet_flag = psarmy_landing
   }
  }
  else = {
   save_event_target_as = psarmy_guard
   solar_system = {
    closest_system = {
     min_steps = 1
     max_steps = 1000
     use_bypasses = no
     limit = { any_fleet_in_system = { psarmy_escort = yes } }
     random_fleet_in_system = {
      limit = { psarmy_escort = yes }
      save_event_target_as = psarmy_guard
     }
    }
   }
   if = {
    limit = { exists = event_target:psarmy_guard event_target:psarmy_guard = { psarmy_escort = yes } }
    clear_orders = yes
    clear_fleet_actions = this
    remove_auto_move_target = yes
    auto_follow_fleet = { target = event_target:psarmy_guard attack_fleet = no }
    set_fleet_flag = psarmy_following
   }
  }
  set_fleet_stance = aggressive
 }
}
'@
 'common/on_actions/psarmy.txt'=@'
on_monthly_pulse = { events = { psarmy.1 } }
on_entering_system_fleet = { events = { psarmy.2 } }
on_fleet_exit_battle = { events = { psarmy.2 } }
'@
 'common/scripted_triggers/psarmy.txt'=@'
psarmy_transport = {
 exists = owner
 exists = controller
 owner = { is_country_type = swarm }
 controller = { is_same_value = root.owner }
 is_ship_class = shipclass_transport
 exists = solar_system
}
psarmy_colony = {
 is_colony = yes
 exists = owner
 exists = controller
 owner = { is_hostile = root.owner NOT = { is_country_type = primitive } }
 controller = { is_hostile = root.owner }
 NOT = { has_planet_flag = exile_planet }
}
psarmy_escort = {
 is_ship_class = shipclass_military
 is_mobile = yes
 exists = owner
 owner = { is_same_value = root.owner }
 exists = controller
 controller = { is_same_value = root.owner }
 exists = solar_system
}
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

$psReplacement=@'
event = {
	id = crisis.240
	hide_window = yes

	is_triggered_only = yes

	trigger = {
		any_country = {
			has_global_flag = ongoing_prethoryn_invasion
			is_country_type = swarm
		}
	}

	immediate = {
		random_country = {
			limit = { is_country_type = swarm }
			save_event_target_as = prethoryn
			owner_species = { save_event_target_as = prethoryn_species }
			random_owned_planet = {
				limit = { is_planet_class = pc_infested }
				create_fleet = {
					name = "NAME_Prethoryn_Armies"
					effect = {
						set_owner = event_target:prethoryn
						while = {
							count = 20
							create_army_transport = {
								ship_name = "NAME_Prethoryn_Transport"
								graphical_culture = "swarm_01"
								army_name = "NAME_Prethoryn_Invaders"
								army_type = "swarm_army"
								species = event_target:prethoryn_species
							}
						}
						set_location = {
							target = PREV
							distance = 10
							angle = random
						}
						fleet_event = { id = psarmy.2 }
					}
				}
			}
		}
	}
}
'@

$rel='events/crisis_events_1.txt'
$source=Read-ReleaseSource $rel
$plan[$rel]=Edit-ReleaseBlock $source 'crisis.240' $psReplacement $false 0 'create_army_transport\s*=\s*\{'

}

# contingency/ContingencyFleetHold-0.1.4.bat
& {
$mode='1'
$files=[ordered]@{
 'events/ctgsiege.txt'=@'
namespace = ctgsiege

# Discovery only. The recurring timer belongs exclusively to ctgsiege.2.
fleet_event = {
 id = ctgsiege.1
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = ctgsiege_watch }
  NOT = { has_fleet_flag = ctgsiege_cleanup }
  OR = {
   has_fleet_flag = ctgsiege_active
   AND = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_local = yes }
  }
 }
 immediate = { fleet_event = { id = ctgsiege.2 } }
}

fleet_event = {
 id = ctgsiege.2
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  remove_fleet_flag = ctgsiege_watch
  # Undo legacy premature locks before testing is_disabled.
  fleet_event = { id = ctgsiege.6 }
  if = {
   limit = {
    OR = {
     has_fleet_flag = ctgsiege_active
     AND = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_local = yes }
    }
   }
   set_timed_fleet_flag = { flag = ctgsiege_watch days = 8 }
   fleet_event = { id = ctgsiege.2 days = 3 }
   if = {
    limit = { is_in_combat = yes }
    # Keep the assignment, but never clear orders during combat.
    remove_fleet_flag = ctgsiege_course
   }
   else_if = {
    limit = { NOT = { AND = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_local = yes } } }
    fleet_event = { id = ctgsiege.4 }
   }
   else_if = {
    limit = { ctgsiege_space_targets = yes }
    # Hand space combat back to the engine before any colony approach.
    if = { limit = { has_fleet_flag = ctgsiege_active } fleet_event = { id = ctgsiege.3 } }
    set_fleet_stance = aggressive
   }
   else_if = {
    limit = {
     NOT = { has_fleet_flag = ctgsiege_cleanup }
     OR = { is_disabled = no has_fleet_flag = ctgsiege_bombard_lock }
    }
    solar_system = {
     if = {
      limit = { any_system_planet = { ctgsiege_colony = yes any_fleet_in_orbit = { is_same_value = root } } }
      random_system_planet = {
       limit = { ctgsiege_colony = yes any_fleet_in_orbit = { is_same_value = root } }
       save_event_target_as = ctgsiege_target
      }
     }
     else_if = {
      limit = { any_system_planet = { ctgsiege_colony = yes has_planet_flag = ctgsiege_pin@root } }
      random_system_planet = {
       limit = { ctgsiege_colony = yes has_planet_flag = ctgsiege_pin@root }
       save_event_target_as = ctgsiege_target
      }
     }
     else = {
      random_system_planet = {
       limit = { ctgsiege_colony = yes }
       save_event_target_as = ctgsiege_target
      }
     }
    }
    fleet_event = { id = ctgsiege.7 }
   }
  }
 }
}

# Guard callbacks before removing a route; never interfere with a live battle.
fleet_event = {
 id = ctgsiege.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { is_in_combat = no }
 immediate = {
  set_timed_fleet_flag = { flag = ctgsiege_cleanup days = 2 }
  if = { limit = { has_fleet_flag = ctgsiege_active } set_event_locked = no }
  remove_fleet_flag = ctgsiege_bombard_lock
  remove_fleet_flag = ctgsiege_passive
  remove_fleet_flag = ctgsiege_course
  remove_fleet_flag = ctgsiege_active
  remove_fleet_flag = ctgsiege_managed
  clear_orders = yes
  clear_fleet_actions = this
  remove_auto_move_target = yes
  if = {
   limit = { exists = solar_system }
   solar_system = {
    every_system_planet = {
     limit = { has_planet_flag = ctgsiege_pin@root }
     remove_planet_flag = ctgsiege_pin@root
    }
   }
  }
  if = { limit = { exists = owner owner = { is_country_type = ai_empire } } set_fleet_stance = aggressive }
 }
}

fleet_event = {
 id = ctgsiege.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { has_fleet_flag = ctgsiege_active }
 immediate = { fleet_event = { id = ctgsiege.3 } }
}

event = {
 id = ctgsiege.5
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  every_country = {
   limit = { is_country_type = ai_empire }
   every_owned_fleet = {
    limit = { is_ship_class = shipclass_military is_mobile = yes }
    fleet_event = { id = ctgsiege.10 }
    fleet_event = { id = ctgsiege.1 }
   }
  }
 }
}

# Migrate existing assignments and release an orbit lock when bombardment ends.
# No orders are cleared here, including during a combat interruption.
fleet_event = {
 id = ctgsiege.6
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  if = {
   limit = { has_fleet_flag = ctgsiege_active NOT = { has_fleet_flag = ctgsiege_managed } }
   set_event_locked = no
   set_fleet_flag = ctgsiege_managed
   remove_fleet_flag = ctgsiege_course
   set_fleet_stance = aggressive
  }
  if = {
   limit = {
    has_fleet_flag = ctgsiege_bombard_lock
    OR = { ctgsiege_enabled = no ctgsiege_line = no ctgsiege_bombing = no ctgsiege_space_targets = yes is_in_combat = yes }
   }
   set_event_locked = no
   remove_fleet_flag = ctgsiege_bombard_lock
   remove_fleet_flag = ctgsiege_course
  }
  if = {
   limit = {
    has_fleet_flag = ctgsiege_passive
    OR = { ctgsiege_enabled = no ctgsiege_line = no ctgsiege_orbit = no ctgsiege_space_targets = yes is_in_combat = yes }
   }
   remove_fleet_flag = ctgsiege_passive
   set_fleet_stance = aggressive
  }
 }
}

fleet_event = {
 id = ctgsiege.7
 hide_window = yes
 is_triggered_only = yes
 trigger = { is_in_combat = no ctgsiege_line = yes ctgsiege_space_targets = no }
 immediate = {
  if = {
   limit = {
    exists = event_target:ctgsiege_target
    event_target:ctgsiege_target = {
     ctgsiege_colony = yes
     solar_system = { is_same_value = root.solar_system }
    }
   }
   if = {
    limit = { event_target:ctgsiege_target = { any_fleet_in_orbit = { is_same_value = root } } }
    # Retain a real orbit intact; changing stance does not clear its actions.
    set_fleet_flag = ctgsiege_active
    set_fleet_flag = ctgsiege_managed
    remove_fleet_flag = ctgsiege_course
    solar_system = {
     every_system_planet = {
      limit = { has_planet_flag = ctgsiege_pin@root NOT = { is_same_value = event_target:ctgsiege_target } }
      remove_planet_flag = ctgsiege_pin@root
     }
    }
    event_target:ctgsiege_target = { set_timed_planet_flag = { flag = ctgsiege_pin@root days = 90 } }
    set_fleet_bombardment_stance = armageddon
    fleet_event = { id = ctgsiege.8 }
   }
   else_if = {
    limit = {
     has_fleet_flag = ctgsiege_managed
     has_fleet_flag = ctgsiege_course
     event_target:ctgsiege_target = { has_planet_flag = ctgsiege_pin@root }
     OR = { has_fleet_order = move_to_system_point_order has_fleet_order = orbit_planet_order }
    }
    # A route flag alone is not proof that its movement order still exists.
    event_target:ctgsiege_target = { set_timed_planet_flag = { flag = ctgsiege_pin@root days = 90 } }
   }
   else = {
    fleet_event = { id = ctgsiege.3 }
    event_target:ctgsiege_target = { set_timed_planet_flag = { flag = ctgsiege_pin@root days = 90 } }
    set_fleet_flag = ctgsiege_active
    set_fleet_flag = ctgsiege_managed
    set_timed_fleet_flag = { flag = ctgsiege_course days = 30 }
    set_fleet_bombardment_stance = armageddon
    queue_actions = { move_to = event_target:ctgsiege_target orbit_planet = event_target:ctgsiege_target }
   }
  }
  else = { fleet_event = { id = ctgsiege.4 } }
 }
}

# A queued orbit does not qualify. Apply the lock only to actual bombardment.
fleet_event = {
 id = ctgsiege.8
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  ctgsiege_enabled = yes
  ctgsiege_line = yes
  ctgsiege_space_targets = no
  ctgsiege_orbit = yes
  is_in_combat = no
  OR = { is_disabled = no has_fleet_flag = ctgsiege_bombard_lock }
 }
 immediate = {
  if = {
   limit = { NOT = { has_fleet_flag = ctgsiege_passive } }
   set_fleet_stance = passive
   set_fleet_flag = ctgsiege_passive
  }
  if = {
   limit = { ctgsiege_bombing = yes NOT = { has_fleet_flag = ctgsiege_bombard_lock } }
   set_fleet_flag = ctgsiege_bombard_lock
   set_event_locked = yes
  }
 }
}

# Orbit hooks update state without starting another recurring timer.
fleet_event = {
 id = ctgsiege.9
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  NOT = { has_fleet_flag = ctgsiege_cleanup }
  OR = { has_fleet_flag = ctgsiege_active AND = { ctgsiege_enabled = yes ctgsiege_line = yes } }
 }
 immediate = {
  fleet_event = { id = ctgsiege.6 }
  fleet_event = { id = ctgsiege.1 }
  if = {
   limit = { ctgsiege_enabled = yes ctgsiege_line = yes ctgsiege_orbit = yes is_in_combat = no }
   solar_system = {
    random_system_planet = {
     limit = { ctgsiege_colony = yes any_fleet_in_orbit = { is_same_value = root } }
     save_event_target_as = ctgsiege_target
    }
   }
   fleet_event = { id = ctgsiege.7 }
  }
 }
}

# Vanilla garrisons keep their defensive assignment and aggressive stance.
fleet_event = {
 id = ctgsiege.10
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  exists = owner owner = { is_country_type = ai_empire }
  is_ship_class = shipclass_military is_garrison = yes
  NOT = { has_fleet_flag = ctgsiege_guard_watch }
 }
 immediate = { fleet_event = { id = ctgsiege.11 } }
}
fleet_event = {
 id = ctgsiege.11
 hide_window = yes
 is_triggered_only = yes
 trigger = { exists = owner owner = { is_country_type = ai_empire } is_garrison = yes }
 immediate = {
  remove_fleet_flag = ctgsiege_guard_watch
  set_timed_fleet_flag = { flag = ctgsiege_guard_watch days = 8 }
  fleet_event = { id = ctgsiege.11 days = 3 }
  fleet_event = { id = ctgsiege.6 }
  if = { limit = { has_fleet_flag = ctgsiege_active is_in_combat = no } fleet_event = { id = ctgsiege.4 } }
  set_fleet_stance = aggressive
 }
}
'@
 'common/scripted_triggers/ctgsiege.txt'=@'
# All checks below are evaluated from a military fleet event.
ctgsiege_enabled = { always = yes }
ctgsiege_line = {
 is_garrison = no
 exists = owner
 exists = controller
 owner = { is_country_type = ai_empire }
 controller = { is_same_value = root.owner }
 is_mobile = yes
 is_ship_class = shipclass_military
 exists = solar_system
}
ctgsiege_colony = {
 is_colony = yes
 exists = owner
 exists = controller
 owner = { is_hostile = root.owner }
 controller = { is_hostile = root.owner }
 NOT = { has_planet_flag = exile_planet }
}
ctgsiege_local = {
 solar_system = { any_system_planet = { ctgsiege_colony = yes } }
}

# Actual local orbit and bombardment, never just a queued action or a route flag.
ctgsiege_orbit = {
 exists = solar_system
 solar_system = {
  any_system_planet = {
   ctgsiege_colony = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}
ctgsiege_bombing = {
 exists = solar_system
 solar_system = {
  any_system_planet = {
   ctgsiege_colony = yes
   has_orbital_bombardment = yes
   any_fleet_in_orbit = { is_same_value = root }
  }
 }
}

# Fleet scope. Every visible hostile space fleet counts, including transports.
ctgsiege_space_targets = {
 exists = solar_system
 solar_system = {
  OR = {
   any_fleet_in_system = { exists = owner is_cloaked = no owner = { is_hostile = root.owner } }
   any_starbase_in_system = { exists = owner owner = { is_hostile = root.owner } }
  }
 }
}
'@
 'common/on_actions/ctgsiege.txt'=@'
on_entering_system_fleet = { events = { ctgsiege.10 ctgsiege.1 } }
on_fleet_exit_battle = { events = { ctgsiege.10 ctgsiege.1 } }
on_monthly_pulse = { events = { ctgsiege.5 } }
on_fleet_enter_orbit = { events = { ctgsiege.9 } }
on_fleet_leave_orbit = { events = { ctgsiege.9 } }
'@
 'events/ctga.txt'=@'
namespace = ctga

event = {
 id = ctga.1
 hide_window = yes
 is_triggered_only = yes
 immediate = {
  every_country = {
   limit = { is_country_type = ai_empire }
   every_owned_fleet = {
    limit = { is_ship_class = shipclass_transport }
    fleet_event = { id = ctga.2 }
    fleet_event = { id = ctga.4 }
   }
  }
 }
}
fleet_event = {
 id = ctga.2
 hide_window = yes
 is_triggered_only = yes
 trigger = { ctga_transport = yes NOT = { has_fleet_flag = ctga_watch } }
 immediate = { fleet_event = { id = ctga.3 } }
}
fleet_event = {
 id = ctga.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { ctga_transport = yes }
 immediate = {
  remove_fleet_flag = ctga_watch
  set_timed_fleet_flag = { flag = ctga_watch days = 3 }
  if = {
   limit = { is_in_combat = no is_disabled = no }
   if = {
    limit = { has_fleet_order = merge_fleet_order }
    clear_orders = yes
    clear_fleet_actions = this
    remove_auto_move_target = yes
    remove_fleet_flag = ctga_following
    remove_fleet_flag = ctga_landing
   }
   # Retire old danger bookkeeping; never request evasive or passive stance.
   remove_fleet_flag = ctga_danger
   if = {
    limit = { solar_system = { any_system_planet = { ctga_colony = yes } } }
    if = {
     limit = { NOT = { has_fleet_flag = ctga_landing } }
     remove_auto_move_target = yes
     if = {
      limit = { NOT = { has_fleet_order = land_armies_order } }
      clear_orders = yes
      clear_fleet_actions = this
     }
     set_fleet_flag = ctga_landing
    }
   }
   else = { remove_fleet_flag = ctga_landing }
   set_fleet_stance = aggressive
  }
  fleet_event = { id = ctga.3 days = 1 }
 }
}

# Called only by the monthly dispatcher, not by the daily watchdog.
fleet_event = {
 id = ctga.4
 hide_window = yes
 is_triggered_only = yes
 trigger = { ctga_transport = yes ctga_idle_transport = yes }
 immediate = {
  # Use self as a non-escort sentinel so another fleet cannot inherit a stale target.
  save_event_target_as = ctga_guard
  solar_system = {
   if = {
    limit = { any_fleet_in_system = { ctga_escort = yes } }
    random_fleet_in_system = {
     limit = { ctga_escort = yes }
     save_event_target_as = ctga_guard
    }
   }
   else = {
    closest_system = {
     min_steps = 1
     max_steps = 1000
     use_bypasses = no
     limit = { any_fleet_in_system = { ctga_escort = yes } }
     random_fleet_in_system = {
      limit = { ctga_escort = yes }
      save_event_target_as = ctga_guard
     }
    }
   }
  }
  if = {
   limit = { exists = event_target:ctga_guard event_target:ctga_guard = { ctga_escort = yes } }
   clear_orders = yes
   clear_fleet_actions = this
   remove_auto_move_target = yes
   auto_follow_fleet = { target = event_target:ctga_guard attack_fleet = no }
   set_fleet_flag = ctga_following
  }
  set_fleet_stance = aggressive
 }
}
'@
 'common/scripted_triggers/ctga.txt'=@'
ctga_transport = {
 exists = owner
 exists = controller
 owner = { is_country_type = ai_empire }
 controller = { is_same_value = root.owner }
 is_ship_class = shipclass_transport
 exists = solar_system
}
ctga_colony = {
 is_colony = yes
 exists = owner
 exists = controller
 owner = { is_hostile = root.owner }
 controller = { is_hostile = root.owner }
 NOT = { has_planet_flag = exile_planet }
}
ctga_escort = {
 is_garrison = no
 is_ship_class = shipclass_military
 is_mobile = yes
 exists = owner
 owner = { is_same_value = root.owner }
 exists = controller
 controller = { is_same_value = root.owner }
 exists = solar_system
}

# A targetless aggressive stance order alone is not a useful assignment.
ctga_idle_transport = {
 is_in_combat = no
 is_disabled = no
 NOR = {
  has_fleet_order = land_armies_order
  has_fleet_order = follow_order
  has_fleet_order = move_to_system_point_order
  has_fleet_order = orbit_planet_order
  has_fleet_order = return_fleet_order
  has_fleet_order = repair_fleet_order
  has_fleet_order = evade_hostiles_order
  has_fleet_order = merge_fleet_order
  has_fleet_order = use_bypass_order
  has_fleet_order = jumpdrive_order
  has_fleet_order = jumpdrive_windup
  has_fleet_order = experimental_subspace_navigation_fleet_order
 }
}
'@
 'common/on_actions/ctga.txt'=@'
on_monthly_pulse = { events = { ctga.1 } }
on_entering_system_fleet = { events = { ctga.2 } }
on_fleet_exit_battle = { events = { ctga.2 } }
'@
}

function Get-CtgaBlock($text,$id){
 $mask=[regex]::Replace($text,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $pat='(?m)^\s*carrier_event\s*=\s*\{\s*id\s*=\s*'+[regex]::Escape($id)+'\b\s+hide_window\s*='
 $found=[regex]::Matches($mask,$pat)
 if($found.Count -ne 1){throw "Expected one $id event block."}
 $start=$found[0].Index;$i=$mask.IndexOf('{',$start)+1;$depth=1
 while($depth -gt 0 -and $i -lt $mask.Length){if($mask[$i] -eq '{'){$depth++};if($mask[$i] -eq '}'){$depth--};$i++}
 if($depth -ne 0){throw "Unbalanced $id block."}
 return @{Start=$start;Length=$i-$start}
}
function Update-CtgaArmy($source){
 $span=Get-CtgaBlock $source 'crisis.2052'
 $block=$source.Substring($span.Start,$span.Length)
 $mask=[regex]::Replace($block,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $pat='carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.2053\s*days\s*=\s*(?<days>\d+)\s*random\s*=\s*(?<random>\d+)\s*\}'
 $hits=[regex]::Matches($mask,$pat)
 if($hits.Count -ne 4){throw 'Expected four army reinforcement intervals.'}
 $old=@(1600,1300,1000,700);$new=@(800,650,500,350)
 for($k=3;$k -ge 0;$k--){
  $m=$hits[$k];$days=[int]$m.Groups['days'].Value;$rand=[int]$m.Groups['random'].Value
  if(!(($days -eq $old[$k] -and $rand -eq 200) -or ($days -eq $new[$k] -and $rand -eq 100))){throw 'Unexpected army reinforcement interval block.'}
  $replacement='carrier_event = { id = crisis.2053 days = '+$new[$k]+' random = 100 }'
  $block=$block.Remove($m.Index,$m.Length).Insert($m.Index,$replacement)
 }
 $source=$source.Remove($span.Start,$span.Length).Insert($span.Start,$block)
 $span=Get-CtgaBlock $source 'crisis.2053';$block=$source.Substring($span.Start,$span.Length)
 $mask=[regex]::Replace($block,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $anchor=[regex]::Matches($mask,'\bcreate_ai_armies\s*=\s*yes\b')
 if($anchor.Count -ne 1 -or $mask -notmatch 'id\s*=\s*crisis\.2052\b'){throw 'Missing army arrival/cycle block.'}
 if($mask -notmatch 'id\s*=\s*ctga\.2\b'){
  $nl=if($source.Contains("`r`n")){"`r`n"}else{"`n"}
  $hook=$nl+'        owner = {'+$nl+'            every_owned_fleet = {'+$nl+'                limit = { is_ship_class = shipclass_transport }'+$nl+'                fleet_event = { id = ctga.2 }'+$nl+'            }'+$nl+'        }'
  $block=$block.Insert($anchor[0].Index+$anchor[0].Length,$hook)
 }
 return $source.Remove($span.Start,$span.Length).Insert($span.Start,$block)
}
foreach($key in $files.Keys){$plan[$key]=$files[$key]+[Environment]::NewLine}
$armyRel='events/crisis_events_3.txt'
$source=$plan[$armyRel]
 $mask=[regex]::Replace($source,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $header='(?m)^\s*carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.2052\b(?:(?!^\s*(?:carrier_event|country_event|planet_event)\s*=\s*\{)[\s\S])*?\bimmediate\s*=\s*\{\s*'
 $gate='if\s*=\s*\{\s*limit\s*=\s*\{\s*owner\s*=\s*\{\s*count_owned_army\s*=\s*\{\s*limit\s*=\s*\{\s*army_type\s*=\s*"?robotic_army"?\s*\}\s*count\s*>\s*140\s*\}\s*\}\s*\}\s*carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.2052\s*days\s*=\s*300\s*\}\s*\}\s*else_'
 $bomb='if\s*=\s*\{\s*limit\s*=\s*\{\s*has_orbital_bombardment\s*=\s*yes\s*\}\s*carrier_event\s*=\s*\{\s*id\s*=\s*crisis\.2052\s*days\s*=\s*300\s*\}\s*\}'
 $matchesArmy=[regex]::Matches($mask,$header+'(?<cap>'+$gate+')?'+$bomb)
 if($matchesArmy.Count -ne 1){throw 'Expected one matching army reinforcement block in crisis.2052. No files changed.'}
 $cap=$matchesArmy[0].Groups['cap']
 if($cap.Success){
  $start=$mask.LastIndexOf('{',$cap.Index)+1
  $newline=if($source.Substring($start,$cap.Index-$start).Contains("`r`n")){"`r`n"}else{"`n"}
  $source=$source.Remove($start,$cap.Index+$cap.Length-$start).Insert($start,$newline+"`t`t# CTGS: defer only during orbital bombardment."+$newline+"`t`t")
  $plan[$armyRel]=$source
 }
 $source=Update-CtgaArmy $source
 $plan[$armyRel]=$source

}

# unbidden/ExtradimensionalSupply-0.1.0.bat
& {
$mode='1'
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
 $src=$plan[$main]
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
foreach($key in $files.Keys){$plan[$key]=$files[$key]}
}

# unbidden/ExtradimensionalFleetAI-0.1.2.bat
& {
$mode='1'
$data=ConvertFrom-Json -InputObject @'
{
 "extra": {
  "common/on_actions/rox_siege.txt": "on_fleet_exit_battle = { events = { roxsiege.1 } }\non_monthly_pulse = { events = { roxsiege.2 } }\non_planet_bombarded = { events = { roxsiege.4 } }\n\non_entering_system_fleet = { events = { roxsiege.3 } }\non_fleet_leave_orbit = { events = { roxsiege.1 } }\n\non_fleet_enter_orbit = { events = { roxsiege.12 } }\non_colony_destroyed = { events = { roxsiege.13 } }\n",
  "common/scripted_triggers/rox_siege.txt": "rox_invader = {\n    OR = {\n        is_country_type = extradimensional\n        is_country_type = extradimensional_2\n        is_country_type = extradimensional_3\n    }\n}\n# Planet scope, ROOT is always the candidate fleet in roxsiege.3.\nrox_colony = {\n    is_colony = yes\n    exists = owner\n    exists = controller\n    owner = { is_hostile = root.owner }\n    controller = { is_hostile = root.owner }\n    NOT = { has_planet_flag = exile_planet }\n    NOT = { has_planet_flag = rox_retiring }\n}\n\nrox_safe = {\n    NOT = {\n        any_fleet_in_system = {\n            exists = owner\n            is_cloaked = no\n            owner = { is_hostile = $FACTION$ }\n        }\n    }\n}\nrox_vacant = {\n    NOR = {\n        exists = starbase\n        any_starbase_in_system = { is_space_citadel = yes }\n        any_ship_in_system = { is_space_citadel_ship_size = yes }\n        exists = space_owner\n        any_system_planet = { is_colony = yes }\n        any_system_planet = { is_under_colonization = yes }\n        has_star_flag = nomad_settling_in_progress\n    }\n}\nrox_site = {\n    rox_vacant = yes\n    rox_safe = { FACTION = root.owner }\n    any_neighbor_system = {\n        exists = starbase\n        any_starbase_in_system = { is_space_citadel = yes }\n        any_ship_in_system = { is_space_citadel_ship_size = yes }\n        exists = space_owner\n        space_owner = { is_same_value = root.owner }\n    }\n}\n\nrox_line_fleet = {\n    exists = owner\n    exists = controller\n    owner = { rox_invader = yes }\n    controller = { is_same_value = root.owner }\n    is_ship_class = shipclass_military\n    is_mobile = yes\n    exists = solar_system\n}\nrox_occupied_system = {\n    solar_system = { any_system_planet = { rox_colony = yes } }\n}\n\nrox_lock_enabled = { always = yes }\nrox_bombing_here = {\n    exists = solar_system\n    solar_system = {\n        any_system_planet = {\n            rox_colony = yes\n            has_orbital_bombardment = yes\n            any_fleet_in_orbit = { is_same_value = root }\n        }\n    }\n}\n\n# Fleet-local guard against callbacks caused by clearing an orbit.\nrox_cleanup_active = {\n    OR = { has_fleet_flag = rox_cleanup has_fleet_flag = rox_cleanup_pending }\n}\n\n# Conservative old-save recovery: an idle, unlocked military fleet in a cleared\n# system, with no actual local orbit. No fleet IDs or planet IDs are used.\nrox_orphan_candidate = {\n    rox_lock_enabled = yes\n    rox_line_fleet = yes\n    rox_cleanup_active = no\n    is_in_combat = no\n    is_disabled = no\n    is_fleet_idle = yes\n    rox_occupied_system = no\n    NOT = { has_fleet_flag = rox_orphan_recovered }\n    NOT = { has_fleet_flag = rox_order_lock }\n    NOT = { has_fleet_flag = rox_passive }\n    solar_system = {\n        NOT = { any_system_planet = { any_fleet_in_orbit = { is_same_value = root } } }\n    }\n}\n",
  "events/rox_siege.txt": "namespace = roxsiege\n\n# Let combat, starbase removal and ownership changes finish first.\nfleet_event = {\n    id = roxsiege.1\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        exists = owner\n        owner = { rox_invader = yes }\n        is_ship_class = shipclass_military\n        is_mobile = yes\n        exists = solar_system\n    }\n    immediate = {\n        if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n        if = {\n            limit = { has_fleet_flag = rox_order_lock }\n            fleet_event = { id = roxsiege.15 days = 1 }\n        }\n        fleet_event = { id = roxsiege.3 days = 1 }\n    }\n}\n\n# Old saves and recovery after interrupted timers.\nevent = {\n    id = roxsiege.2\n    hide_window = yes\n    is_triggered_only = yes\n    immediate = {\n        every_country = {\n            limit = { rox_invader = yes }\n            every_owned_fleet = {\n                limit = { is_ship_class = shipclass_constructor }\n                fleet_event = { id = roxsiege.6 }\n            }\n            every_owned_fleet = {\n                limit = {\n                    is_ship_class = shipclass_military\n                    is_mobile = yes\n                }\n                fleet_event = { id = roxsiege.12 }\n                fleet_event = { id = roxsiege.3 }\n                fleet_event = { id = roxsiege.17 }\n            }\n        }\n    }\n}\n\n\n# Entry, post-battle, orbit departure and monthly repair. Only one live timer per fleet.\nfleet_event = {\n    id = roxsiege.3\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        rox_lock_enabled = yes\n        rox_cleanup_active = no\n        rox_line_fleet = yes\n        NOT = { has_fleet_flag = rox_watch }\n        rox_occupied_system = yes\n    }\n    immediate = {\n        fleet_event = { id = roxsiege.10 }\n    }\n}\n\n# All state used for movement expires even if the chain is interrupted.\nfleet_event = {\n    id = roxsiege.10\n    hide_window = yes\n    is_triggered_only = yes\n    immediate = {\n        fleet_event = { id = roxsiege.12 }\n        if = { limit = { has_fleet_flag = rox_watch } remove_fleet_flag = rox_watch }\n        if = {\n            limit = { rox_lock_enabled = yes rox_line_fleet = yes rox_occupied_system = yes }\n            set_timed_fleet_flag = { flag = rox_watch days = 12 }\n            fleet_event = { id = roxsiege.10 days = 5 }\n            if = {\n                limit = { NOT = { has_fleet_flag = rox_brake } }\n                set_timed_fleet_flag = { flag = rox_brake days = 20 }\n                every_controlled_ship = {\n                    if = { limit = { has_modifier = rox_local_charge } remove_modifier = rox_local_charge }\n                    add_modifier = { modifier = rox_local_charge days = 30 }\n                }\n            }\n            if = {\n                limit = {\n                    is_in_combat = no\n                    is_disabled = no\n                    NOT = {\n                        solar_system = {\n                            any_system_planet = {\n                                rox_colony = yes\n                                has_orbital_bombardment = yes\n                                any_fleet_in_orbit = { is_same_value = root }\n                            }\n                        }\n                    }\n                }\n                if = {\n                    limit = {\n                        OR = {\n                            NOT = { has_fleet_flag = rox_course }\n                            NOT = {\n                                solar_system = {\n                                    any_system_planet = {\n                                        rox_colony = yes\n                                        OR = { has_planet_flag = rox_focus@root has_planet_flag = rox_pin@root }\n                                    }\n                                }\n                            }\n                        }\n                    }\n                    fleet_event = { id = roxsiege.11 }\n                }\n            }\n        }\n        else = {\n            every_controlled_ship = {\n                limit = { has_modifier = rox_local_charge }\n                remove_modifier = rox_local_charge\n            }\n            if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n            if = { limit = { has_fleet_flag = rox_brake } remove_fleet_flag = rox_brake }\n        }\n    }\n}\n\n# Recheck fleet location at every decision. Never orbit a stale target in another system.\nfleet_event = {\n    id = roxsiege.11\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { rox_cleanup_active = no rox_lock_enabled = yes rox_line_fleet = yes is_in_combat = no rox_occupied_system = yes }\n    immediate = {\n        solar_system = {\n            if = {\n                limit = { root = { has_fleet_flag = rox_passive } any_system_planet = { rox_colony = yes has_planet_flag = rox_pin@root } }\n                random_system_planet = {\n                    limit = { rox_colony = yes has_planet_flag = rox_pin@root }\n                    save_event_target_as = rox_goal\n                }\n            }\n            else_if = {\n                limit = { any_system_planet = { rox_colony = yes has_planet_flag = rox_focus@root } }\n                random_system_planet = {\n                    limit = { rox_colony = yes has_planet_flag = rox_focus@root }\n                    save_event_target_as = rox_goal\n                }\n            }\n            else_if = {\n                limit = {\n                    any_system_planet = {\n                        rox_colony = yes\n                        has_orbital_bombardment = no\n                        NOT = { has_planet_flag = rox_pending }\n                    }\n                }\n                random_system_planet = {\n                    limit = {\n                        rox_colony = yes\n                        has_orbital_bombardment = no\n                        NOT = { has_planet_flag = rox_pending }\n                    }\n                    save_event_target_as = rox_goal\n                }\n            }\n            else = {\n                random_system_planet = {\n                    limit = { rox_colony = yes }\n                    save_event_target_as = rox_goal\n                }\n            }\n        }\n        if = {\n            limit = {\n                exists = event_target:rox_goal\n                event_target:rox_goal = {\n                    rox_colony = yes\n                    solar_system = { is_same_value = root.solar_system }\n                }\n            }\n            if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n            set_timed_fleet_flag = { flag = rox_course days = 30 }\n            event_target:rox_goal = {\n                if = {\n                    limit = { NOT = { has_planet_flag = rox_focus@root } }\n                    set_timed_planet_flag = { flag = rox_focus@root days = 180 }\n                }\n                if = {\n                    limit = { NOT = { has_planet_flag = rox_pending } }\n                    set_timed_planet_flag = { flag = rox_pending days = 90 }\n                }\n            }\n            if = {\n                limit = { has_fleet_flag = rox_order_lock }\n                set_event_locked = no\n                remove_fleet_flag = rox_order_lock\n            }\n            set_fleet_flag = rox_managed\n            clear_orders = yes\n            clear_fleet_actions = this\n            remove_auto_move_target = yes\n            set_fleet_bombardment_stance = armageddon\n            queue_actions = {\n                move_to = event_target:rox_goal\n                orbit_planet = event_target:rox_goal\n            }\n        }\n    }\n}\n\n# Confirm bombardment before applying the order lock.\ncarrier_event = {\n    id = roxsiege.4\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        has_planet_flag = rox_pending\n        from = { rox_invader = yes }\n    }\n    immediate = {\n        remove_planet_flag = rox_pending\n        every_fleet_in_orbit = {\n            limit = { is_ship_class = shipclass_military exists = owner owner = { rox_invader = yes } }\n            fleet_event = { id = roxsiege.12 }\n        }\n    }\n}\n\n# Only supplement idle builders. A destination is reserved per fleet, never per save ID.\nfleet_event = {\n    id = roxsiege.6\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        exists = owner\n        owner = { rox_invader = yes }\n        is_ship_class = shipclass_constructor\n        exists = controller\n        controller = { is_same_value = root.owner }\n        any_controlled_ship = { is_ship_size = construction_ship_ed }\n        is_in_combat = no\n        exists = solar_system\n        NOT = { has_fleet_flag = rox_building }\n    }\n    immediate = {\n        if = {\n            limit = {\n                solar_system = {\n                    rox_site = yes\n                    OR = { has_star_flag = rox_claim@root NOT = { has_star_flag = rox_reserved } }\n                }\n                OR = { is_fleet_idle = yes solar_system = { has_star_flag = rox_claim@root } }\n            }\n            solar_system = {\n                save_event_target_as = rox_worksite\n                set_timed_star_flag = { flag = rox_reserved days = 120 }\n            }\n            set_timed_fleet_flag = { flag = rox_building days = 120 }\n            fleet_event = { id = roxsiege.7 days = 90 }\n        }\n        else_if = {\n            limit = { is_fleet_idle = yes NOT = { has_fleet_flag = rox_travel } }\n            solar_system = {\n                closest_system = {\n                    limit = {\n                        rox_site = yes\n                        NOT = { has_star_flag = rox_reserved }\n                    }\n                    use_bypasses = no\n                    min_steps = 1\n                    max_steps = 6\n                    set_timed_star_flag = { flag = rox_reserved days = 360 }\n                    set_timed_star_flag = { flag = rox_claim@root days = 360 }\n                    save_event_target_as = rox_destination\n                    root = {\n                        set_timed_fleet_flag = { flag = rox_travel days = 360 }\n                        queue_actions = { move_to = event_target:rox_destination }\n                    }\n                }\n            }\n        }\n    }\n}\nfleet_event = {\n    id = roxsiege.7\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        exists = owner\n        owner = { rox_invader = yes }\n        is_ship_class = shipclass_constructor\n        exists = controller\n        controller = { is_same_value = root.owner }\n        any_controlled_ship = { is_ship_size = construction_ship_ed }\n        is_in_combat = no\n        exists = solar_system\n        exists = event_target:rox_worksite\n        solar_system = { is_same_value = event_target:rox_worksite rox_site = yes }\n    }\n    immediate = {\n        solar_system = {\n            create_starbase = { size = starbase_exd_0 owner = root.owner }\n            random_ship_in_system = {\n                limit = { is_ship_size = starbase_exd_0 owner = { is_same_value = root.owner } }\n                ship_event = { id = crisis.1300 }\n                ship_event = { id = crisis.1310 }\n            }\n        }\n        remove_fleet_flag = rox_travel\n    }\n}\n\n# In orbit only. Retain the assignment during a short combat interruption.\nfleet_event = {\n    id = roxsiege.12\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        rox_cleanup_active = no\n        OR = { has_fleet_flag = rox_managed has_fleet_flag = rox_order_lock has_fleet_flag = rox_passive rox_line_fleet = yes }\n    }\n    immediate = {\n        if = {\n            limit = { rox_lock_enabled = no }\n            if = {\n                limit = { OR = { has_fleet_flag = rox_managed has_fleet_flag = rox_order_lock has_fleet_flag = rox_passive } }\n                fleet_event = { id = roxsiege.14 }\n            }\n        }\n        else_if = {\n            limit = {\n                rox_line_fleet = yes\n                solar_system = {\n                    any_system_planet = {\n                        rox_colony = yes\n                        any_fleet_in_orbit = { is_same_value = root }\n                    }\n                }\n            }\n            set_fleet_flag = rox_managed\n            solar_system = {\n                every_system_planet = {\n                    limit = {\n                        has_planet_flag = rox_pin@root\n                        NOT = { any_fleet_in_orbit = { is_same_value = root } }\n                    }\n                    remove_planet_flag = rox_pin@root\n                }\n                random_system_planet = {\n                    limit = { rox_colony = yes any_fleet_in_orbit = { is_same_value = root } }\n                    if = { limit = { has_planet_flag = rox_pin@root } remove_planet_flag = rox_pin@root }\n                    set_timed_planet_flag = { flag = rox_pin@root days = 45 }\n                }\n            }\n            if = {\n                limit = { NOT = { has_fleet_flag = rox_passive } }\n                set_fleet_flag = rox_passive\n                set_fleet_stance = passive\n            }\n            # Never clear a working orbit. Lock only after bombardment starts.\n            if = {\n                limit = {\n                    rox_bombing_here = yes\n                    is_in_combat = no\n                    is_disabled = no\n                    NOT = { has_fleet_flag = rox_order_lock }\n                }\n                set_fleet_flag = rox_order_lock\n                set_event_locked = yes\n            }\n            else_if = {\n                limit = { has_fleet_flag = rox_order_lock rox_bombing_here = no }\n                set_event_locked = no\n                remove_fleet_flag = rox_order_lock\n            }\n        }\n        else_if = {\n            limit = {\n                has_fleet_flag = rox_passive\n                rox_line_fleet = yes\n                solar_system = { any_system_planet = { rox_colony = yes has_planet_flag = rox_pin@root } }\n            }\n            set_fleet_flag = rox_managed\n            solar_system = {\n                every_system_planet = {\n                    limit = { rox_colony = yes has_planet_flag = rox_pin@root }\n                    remove_planet_flag = rox_pin@root\n                    set_timed_planet_flag = { flag = rox_pin@root days = 45 }\n                }\n            }\n            if = {\n                limit = { has_fleet_flag = rox_order_lock }\n                set_event_locked = no\n                remove_fleet_flag = rox_order_lock\n                if = { limit = { has_fleet_flag = rox_course } remove_fleet_flag = rox_course }\n            }\n        }\n        else_if = {\n            limit = {\n                OR = {\n                    has_fleet_flag = rox_passive\n                    has_fleet_flag = rox_order_lock\n                    AND = {\n                        has_fleet_flag = rox_managed\n                        NOT = {\n                            solar_system = {\n                                any_system_planet = {\n                                    rox_colony = yes\n                                    OR = { has_planet_flag = rox_focus@root has_planet_flag = rox_pin@root }\n                                }\n                            }\n                        }\n                    }\n                }\n            }\n            fleet_event = { id = roxsiege.14 }\n        }\n    }\n}\n\n# Runs before the planet loses its owner. Other colonies' fleets stay passive.\ncarrier_event = {\n    id = roxsiege.13\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { carrier_is_type = planet exists = solar_system }\n    immediate = {\n        set_timed_planet_flag = { flag = rox_retiring days = 3 }\n        solar_system = {\n            every_fleet_in_system = {\n                limit = {\n                    OR = { has_fleet_flag = rox_managed has_fleet_flag = rox_passive has_fleet_flag = rox_order_lock }\n                    root = { OR = { has_planet_flag = rox_pin@prev has_planet_flag = rox_focus@prev } }\n                }\n                fleet_event = { id = roxsiege.14 }\n            }\n        }\n    }\n}\n\nfleet_event = {\n    id = roxsiege.14\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        NOT = { has_fleet_flag = rox_cleanup }\n        OR = { has_fleet_flag = rox_managed has_fleet_flag = rox_passive has_fleet_flag = rox_order_lock has_fleet_flag = rox_cleanup_pending }\n    }\n    immediate = {\n        if = {\n            limit = { is_in_combat = yes }\n            set_fleet_flag = rox_cleanup_pending\n            fleet_event = { id = roxsiege.14 days = 5 }\n        }\n        else = {\n            # Set the guard before unlocking/clearing: those effects can fire orbit callbacks.\n            set_timed_fleet_flag = { flag = rox_cleanup days = 2 }\n            if = {\n                limit = { has_fleet_flag = rox_order_lock }\n                set_event_locked = no\n                remove_fleet_flag = rox_order_lock\n            }\n            clear_orders = yes\n            clear_fleet_actions = this\n            remove_auto_move_target = yes\n            remove_fleet_flag = rox_managed\n            remove_fleet_flag = rox_cleanup_pending\n            remove_fleet_flag = rox_passive\n            remove_fleet_flag = rox_course\n            remove_fleet_flag = rox_brake\n            if = {\n                limit = { exists = solar_system }\n                solar_system = {\n                    every_system_planet = {\n                        limit = { OR = { has_planet_flag = rox_pin@root has_planet_flag = rox_focus@root } }\n                        remove_planet_flag = rox_pin@root\n                        remove_planet_flag = rox_focus@root\n                    }\n                }\n            }\n            every_controlled_ship = {\n                limit = { has_modifier = rox_local_charge }\n                remove_modifier = rox_local_charge\n            }\n            if = {\n                limit = { exists = owner owner = { rox_invader = yes } is_ship_class = shipclass_military }\n                set_fleet_stance = aggressive\n            }\n            # Existing watch chains keep their single timer; otherwise discover the next target.\n            fleet_event = { id = roxsiege.3 days = 3 }\n        }\n    }\n}\n\n# Re-enter only the same pinned local orbit, without waiting for a monthly AI decision.\nfleet_event = {\n    id = roxsiege.15\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { has_fleet_flag = rox_order_lock }\n    immediate = {\n        fleet_event = { id = roxsiege.12 }\n        if = {\n            limit = {\n                rox_lock_enabled = yes\n                rox_line_fleet = yes\n                has_fleet_flag = rox_passive\n                is_in_combat = no\n                is_disabled = no\n                solar_system = {\n                    any_system_planet = { rox_colony = yes has_planet_flag = rox_pin@root }\n                    NOT = { any_system_planet = { rox_colony = yes any_fleet_in_orbit = { is_same_value = root } } }\n                }\n            }\n            fleet_event = { id = roxsiege.11 }\n        }\n    }\n}\n\n# Recheck after five days. Repair at most once per fleet; leave moving, fighting,\n# disabled or orbiting fleets and systems with eligible hostile colonies alone.\nfleet_event = {\n    id = roxsiege.16\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = { has_fleet_flag = rox_orphan_check rox_orphan_candidate = yes }\n    immediate = {\n        set_fleet_flag = rox_orphan_recovered\n        set_timed_fleet_flag = { flag = rox_cleanup days = 2 }\n        remove_fleet_flag = rox_orphan_check\n        clear_orders = yes\n        clear_fleet_actions = this\n        remove_auto_move_target = yes\n    }\n}\n\n# Enter fleet-event scope before evaluating predicates that use ROOT.owner.\nfleet_event = {\n    id = roxsiege.17\n    hide_window = yes\n    is_triggered_only = yes\n    trigger = {\n        rox_orphan_candidate = yes\n        NOT = { has_fleet_flag = rox_orphan_check }\n    }\n    immediate = {\n        set_timed_fleet_flag = { flag = rox_orphan_check days = 10 }\n        fleet_event = { id = roxsiege.16 days = 5 }\n    }\n}\n",
  "common/static_modifiers/rox_local_siege.txt": "# Temporary charge delay, not a permanent fleet lock.\nrox_local_charge = { ship_windup_mult = 100 }\n"
 }
}
'@
$enc=[Text.Encoding]::GetEncoding(28591)
$files=[ordered]@{}
foreach($item in $data.extra.PSObject.Properties){$files[$item.Name]=[string]$item.Value}
foreach($key in $files.Keys){$plan[$key]=$files[$key]}
}

# legacy-crises-common/CrisisColonyCensus-0.1.0.bat
& {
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

}

# contingency/ContingencyHubRecovery-0.1.1.bat
& {

# Validate the native effect we invoke. Only required code blocks are checked.
$nativePath=Join-Path $root 'common/scripted_effects/00_scripted_effects.txt'
$native=$enc.GetString([IO.File]::ReadAllBytes($nativePath))
$mask=[regex]::Replace($native,'#[^\r\n]*',{param($m) ' '*$m.Length})
$hits=[regex]::Matches($mask,'(?m)^destroy_machine_world\s*=\s*\{')
if($hits.Count -ne 1){throw 'Expected one native destroy_machine_world block.'}
$a=$hits[0].Index;$b=$mask.IndexOf('{',$a)+1;$depth=1
while($depth -gt 0 -and $b -lt $mask.Length){if($mask[$b] -eq '{'){$depth++};if($mask[$b] -eq '}'){$depth--};$b++}
if($depth){throw 'Unbalanced native destroy_machine_world block.'}
$body=$mask.Substring($a,$b-$a)
foreach($anchor in @('change_pc\s*=\s*pc_broken','which\s*=\s*"?machine_worlds_destroyed"?','id\s*=\s*crisis\.2035')){
 if($body -notmatch $anchor){throw 'Missing required native core-destruction code block.'}
}
$files=[ordered]@{
 'events/cthub.txt'=@'
namespace = cthub

# Native hubs activate in stages. Once all four are observed operational, keep
# recovery armed through later losses, but only while the crisis is active.
event = {
 id = cthub.1
 hide_window = yes
 is_triggered_only = yes
 trigger = { cthub_crisis_active = yes }
 immediate = {
  if = {
   limit = { NOT = { has_global_flag = cthub_monitoring_started } }
   if = {
    limit = { cthub_four_cores_ready = yes }
    set_global_flag = cthub_monitoring_started
   }
  }
  if = {
   limit = { has_global_flag = cthub_monitoring_started }
   every_galaxy_planet = {
    limit = { cthub_initial_core = yes cthub_normal = no }
    carrier_event = { id = cthub.2 }
   }
  }
  # Count after repair so a Heart revealed by the last repair is included.
  random_country = {
   limit = { has_event_chain = ai_crisis_chain }
   country_event = { id = cthub.3 }
  }
 }
}

carrier_event = {
 id = cthub.2
 hide_window = yes
 is_triggered_only = yes
 trigger = {
  cthub_crisis_active = yes
  has_global_flag = cthub_monitoring_started
  cthub_initial_core = yes
  cthub_normal = no
 }
 immediate = {
  random_country = {
   limit = { is_country_type = ai_empire }
   save_event_target_as = AI_crisis
  }
  # A stale colossus flag must not suppress the vanilla conversion to pc_broken.
  # Genuine colossus remnants were already excluded by cthub_destroyed.
  remove_carrier_flag = destroyed_by_colossus
  destroy_machine_world = yes
 }
}

country_event = {
 id = cthub.3
 hide_window = yes
 is_triggered_only = yes
 trigger = { cthub_crisis_active = yes has_event_chain = ai_crisis_chain }
 immediate = {
  set_variable = { which = cthub_active value = 0 }
  if = {
   limit = { has_global_flag = ai_invasion_ongoing }
   every_galaxy_planet = {
    limit = {
     OR = { cthub_initial_core = yes has_planet_flag = machine_lair }
     cthub_operational = yes
    }
    root = { change_variable = { which = cthub_active value = 1 } }
   }
  }
  every_country = {
   limit = { has_event_chain = ai_crisis_chain }
   reset_event_chain_counter = { event_chain = ai_crisis_chain counter = active_machine_worlds }
   add_event_chain_counter = {
    event_chain = ai_crisis_chain
    counter = active_machine_worlds
    amount = root.cthub_active
   }
  }
 }
}
'@
 'common/on_actions/cthub.txt'=@'
on_monthly_pulse = { events = { cthub.1 } }
'@
 'common/scripted_triggers/cthub.txt'=@'
# Discovery, recovery and census stop when the invasion or its event chain ends.
cthub_crisis_active = {
 has_global_flag = ai_invasion_ongoing
 NOT = { has_global_flag = ai_invasion_defeated }
 any_country = { is_country_type = ai_empire }
 any_country = { has_event_chain = ai_crisis_chain }
}

# Identity flags also exist on dormant candidates. Arm recovery only after all
# four distinct initial hubs are actual, operational Contingency colonies.
cthub_four_cores_ready = {
 any_galaxy_planet = { has_planet_flag = machine_world_1 is_colony = yes cthub_initial_core = yes cthub_operational = yes }
 any_galaxy_planet = { has_planet_flag = machine_world_2 is_colony = yes cthub_initial_core = yes cthub_operational = yes }
 any_galaxy_planet = { has_planet_flag = machine_world_3 is_colony = yes cthub_initial_core = yes cthub_operational = yes }
 any_galaxy_planet = { has_planet_flag = machine_world_4 is_colony = yes cthub_initial_core = yes cthub_operational = yes }
}

# Planet identity survives changes of class. The Heart is not an initial core.
cthub_initial_core = {
 OR = {
  has_planet_flag = machine_world_1
  has_planet_flag = machine_world_2
  has_planet_flag = machine_world_3
  has_planet_flag = machine_world_4
 }
 NOT = { has_planet_flag = machine_lair }
}

cthub_operational = {
 is_planet_class = pc_ai
 exists = owner
 owner = { is_country_type = ai_empire }
 exists = controller
 controller = { is_country_type = ai_empire }
}

# Normal terminal results from vanilla destruction / planet-killer scripts.
cthub_destroyed = {
 OR = {
  is_planet_class = pc_broken
  is_planet_class = pc_shattered
  is_planet_class = pc_shattered_2
  is_planet_class = pc_shielded
  AND = {
   is_planet_class = pc_toxic
   has_carrier_flag = destroyed_by_colossus
  }
 }
}

cthub_normal = {
 OR = { cthub_operational = yes cthub_destroyed = yes }
}
'@
}
foreach($key in $files.Keys){$plan[$key]=$files[$key]+[Environment]::NewLine}

}

# legacy-crises-common/CrisisMilitaryReinforcements-0.1.0.bat
& {

function Update-MilitaryCount($text,$id,$caps,$op){
 $mask=[regex]::Replace($text,'#[^\r\n]*',{param($m) ' '*$m.Length})
 $hits=[regex]::Matches($mask,'(?m)^\s*(?:carrier_)?event\s*=\s*\{\s*id\s*=\s*'+[regex]::Escape($id)+'\b\s+hide_window\s*=')
 if($hits.Count -ne 1){throw "Expected one $id definition."}
 $a=$hits[0].Index;$b=$mask.IndexOf('{',$a)+1;$depth=1
 while($depth -gt 0 -and $b -lt $mask.Length){if($mask[$b] -eq '{'){$depth++};if($mask[$b] -eq '}'){$depth--};$b++}
 if($depth){throw "Unbalanced $id definition."}
 $body=$text.Substring($a,$b-$a)
 foreach($cap in $caps){
  $bm=[regex]::Replace($body,'#[^\r\n]*',{param($m) ' '*$m.Length})
  $raw='\bnum_ships\s*'+$op+'\s*'+$cap+'\b'
  $fixed='\bcount_owned_ship\s*=\s*\{\s*limit\s*=\s*\{\s*is_ship_class\s*=\s*shipclass_military\s*\}\s*count\s*'+$op+'\s*'+$cap+'\s*\}'
  $old=[regex]::Matches($bm,$raw);$new=[regex]::Matches($bm,$fixed)
  if(($old.Count+$new.Count) -ne 1){throw "Missing or ambiguous ship count block in $id ($cap)."}
  if($old.Count -eq 1){
   $h=$old[0]
   $body=$body.Remove($h.Index,$h.Length).Insert($h.Index,"count_owned_ship = { limit = { is_ship_class = shipclass_military } count $op $cap }")
  }
 }
 return $text.Remove($a,$b-$a).Insert($a,$body)
}
foreach($entry in @(@('events/crisis_events_1.txt','crisis.206',@(750,2000),'<'),@('events/crisis_events_3.txt','crisis.2050',@(2000),'>'))){
 $rel=$entry[0]
 $source=if($plan.Contains($rel)){$plan[$rel]}else{$enc.GetString([IO.File]::ReadAllBytes((Join-Path $root $rel)))}
 $plan[$rel]=Update-MilitaryCount $source $entry[1] $entry[2] $entry[3]
}

}
 foreach($rel in $targets){
  if(!$plan.Contains($rel) -or !$plan[$rel]){throw "Missing output: $rel"}
 }
 if($mode -eq '3'){Write-Host 'All nine modules matched. No files written.';return}
}elseif($mode -eq '4'){
 $switches=@{'pshold'='pshold_enabled';'ctgsiege'='ctgsiege_enabled';'rox_siege'='rox_lock_enabled'}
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
if(!$plan.Count){Write-Host 'No integrated installation found.';return}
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
}else{Write-Host 'All nine modules installed. Keep the BAT and SCAR-010 backups.'}
