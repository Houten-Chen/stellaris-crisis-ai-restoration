@echo off
setlocal DisableDelayedExpansion
set "LCR_FILE=%~f0"
set "LCR_MODE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=[IO.File]::ReadAllText($env:LCR_FILE);$p=$s.Substring($s.IndexOf('# LCR'+'-PS-BEGIN')); & ([scriptblock]::Create($p))}catch{Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red;exit 1}"
set "LCR_RC=%errorlevel%"
if "%~1"=="" pause
exit /b %LCR_RC%
# LCR-PS-BEGIN
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetDirectoryName($env:LCR_FILE)
$mode=$env:LCR_MODE
Write-Host 'Legacy Crisis Starbases 0.1.2 | Stellaris 4.6.2 | Experimental'
Write-Host 'Close the game first. This changes the checksum. Keep a separate save.'
if(!$mode){$mode=Read-Host '1 Install   2 Restore   Enter Quit'}
if($mode -notin '1','2'){return}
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
function Get-LcrBackup($rel){return Join-Path $root ('LCR-012-'+$rel.Replace('/','-')+'.bak')}
function Set-LcrText($path,$text){
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 [IO.File]::WriteAllBytes($tmp,$enc.GetBytes($text))
 if([IO.File]::Exists($path)){
  [IO.File]::Replace($tmp,$path,($tmp+'.old'))
  [IO.File]::Delete($tmp+'.old')
 }else{[IO.File]::Move($tmp,$path)}
}
if($mode -eq '2'){
 foreach($rel in $files){
  $path=Join-Path $root $rel
  $bak=Get-LcrBackup $rel
  if([IO.File]::Exists($bak)){
   Set-LcrText $path ($enc.GetString([IO.File]::ReadAllBytes($bak)))
   [IO.File]::Delete($bak)
  }elseif([IO.File]::Exists($bak+'.added')){
   [IO.File]::Delete($path)
   [IO.File]::Delete($bak+'.added')
  }
 }
 Write-Host 'Restore complete.'
 return
}
# Mask comments and quoted strings without changing character positions.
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
  $prior=Get-LcrOne $b $pattern '0.1.1 completion callback'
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
foreach($rel in $files){
 $path=Join-Path $root $rel
 $bak=Get-LcrBackup $rel
 if(![IO.File]::Exists($bak) -and ![IO.File]::Exists($bak+'.added')){
  if([IO.File]::Exists($path)){[IO.File]::Copy($path,$bak)}
  else{[IO.File]::WriteAllText($bak+'.added','Added by Legacy Crisis Starbases')}
 }
}
foreach($rel in $files){Set-LcrText (Join-Path $root $rel) $out[$rel]}
Write-Host 'Installed. Keep this BAT and the LCR-012 backup files for restore.'

