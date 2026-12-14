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
Write-Host 'Legacy Crisis Starbases 0.1.0 | Stellaris 4.6.2 (9281) | experimental'
Write-Host "Folder: $root"
Write-Host 'Requires vanilla event files. Do not stack with other crisis patches.'
Write-Host 'Changes checksum. Use a separate test save. Restore this layer first.'
if(!$mode){
 Write-Host '1 Install   2 Restore   3 Check only   Enter Quit'
 $mode=Read-Host 'Choice'
 if(!$mode){return}
}
if($mode -notin '1','2','3'){throw 'Invalid choice'}
if($mode -ne '3' -and (Get-Process -Name stellaris -ErrorAction SilentlyContinue)){throw 'Close Stellaris first.'}
$spec=ConvertFrom-Json -InputObject @'
[
 {
  "path": "events/crisis_events_1.txt",
  "base": "fa4319000d04dfda05ae988c5764cf267ac461e417c24c7c3d4470987becccbd",
  "after": "7f01ace533ac0b6469489ec36f8f7c82cdd6437ce696e214d9bfdec9d8013222",
  "ops": [
   {
    "start": 4185,
    "end": 4240,
    "txt": "        if = {\n            limit = { exists = event_target:starbase_system }\n            event_target:starbase_system = { remove_star_flag = lcr_main_clearing }\n            country_event = { id = lcrbase.1 }\n        }"
   },
   {
    "start": 4170,
    "end": 4173,
    "txt": "        solar_system = { save_event_target_as = starbase_system }\n        if = {\n            limit = { is_space_citadel = yes }\n            from.owner = { country_event = { id = lcrbase.1 days = 5 } }\n        }\n        else = {\n            solar_system = {\n                set_timed_star_flag = { flag = lcr_main_clearing days = 6 }\n                set_timed_star_flag = { flag = lcr_replace_orbitals days = 6 }\n            }\n            from.owner = { country_event = { id = crisis.266 days = 5 } }\n        }"
   },
   {
    "start": 4162,
    "end": 4166,
    "txt": ""
   },
   {
    "start": 2978,
    "end": 3020,
    "txt": "        if = {\n            limit = {\n                is_planet_class = pc_infested\n                is_colony = yes\n                exists = owner\n                owner = { is_country_type = swarm }\n            }\n            solar_system = { save_event_target_as = starbase_system }\n            owner = { country_event = { id = lcrbase.1 days = 1 } }\n        }"
   },
   {
    "start": 2953,
    "end": 2952,
    "txt": "        if = {\n            limit = { is_artificial = yes OR = { is_ringworld = yes is_planet_class = pc_habitat } }\n            solar_system = { save_event_target_as = starbase_system }\n            controller = { country_event = { id = lcrbase.1 days = 1 } }\n        }"
   }
  ]
 },
 {
  "path": "events/crisis_events_2.txt",
  "base": "72b2ddb44f3b4d7a232cb0d761cf690bd5c1b1c287bb64e0003a8612fe0e3fff",
  "after": "f3f82b87450906422c2579e8b3e248b975260a93fe56cd2bbcd1ed3e5aba262b",
  "ops": [
   {
    "start": 4147,
    "end": 4198,
    "txt": "        if = {\n            limit = { exists = event_target:starbase_system }\n            event_target:starbase_system = { remove_star_flag = lcr_main_clearing }\n            country_event = { id = lcrbase.1 }\n        }"
   },
   {
    "start": 4132,
    "end": 4135,
    "txt": "        solar_system = { save_event_target_as = starbase_system }\n        if = {\n            limit = { is_space_citadel = yes }\n            from.owner = { country_event = { id = lcrbase.1 days = 5 } }\n        }\n        else = {\n            solar_system = {\n                set_timed_star_flag = { flag = lcr_main_clearing days = 6 }\n                set_timed_star_flag = { flag = lcr_replace_orbitals days = 6 }\n            }\n            from.owner = { country_event = { id = crisis.1321 days = 5 } }\n        }"
   },
   {
    "start": 4124,
    "end": 4128,
    "txt": ""
   },
   {
    "start": 859,
    "end": 887,
    "txt": ""
   },
   {
    "start": 797,
    "end": 796,
    "txt": "        solar_system = { save_event_target_as = starbase_system }\n        from = { country_event = { id = lcrbase.1 days = 1 } }"
   }
  ]
 },
 {
  "path": "events/crisis_events_3.txt",
  "base": "036d912bad15a15d2dac16729a69a61cf767621750459831c347c4b44334f834",
  "after": "8780b36e5ddb677dd9cbe29053e8797533fa0851f0c021d66371939b7125b157",
  "ops": [
   {
    "start": 4726,
    "end": 4777,
    "txt": "        if = {\n            limit = { exists = event_target:starbase_system }\n            event_target:starbase_system = { remove_star_flag = lcr_main_clearing }\n            country_event = { id = lcrbase.1 }\n        }"
   },
   {
    "start": 4711,
    "end": 4714,
    "txt": "        solar_system = { save_event_target_as = starbase_system }\n        if = {\n            limit = { is_space_citadel = yes }\n            from.owner = { country_event = { id = lcrbase.1 days = 5 } }\n        }\n        else = {\n            solar_system = {\n                set_timed_star_flag = { flag = lcr_main_clearing days = 6 }\n                set_timed_star_flag = { flag = lcr_replace_orbitals days = 6 }\n            }\n            from.owner = { country_event = { id = crisis.2611 days = 5 } }\n        }"
   },
   {
    "start": 4703,
    "end": 4707,
    "txt": ""
   },
   {
    "start": 2045,
    "end": 2087,
    "txt": "        if = {\n            limit = { is_colony = yes exists = owner owner = { is_same_value = event_target:contingency } }\n            solar_system = { save_event_target_as = starbase_system }\n            owner = { country_event = { id = lcrbase.1 days = 1 } }\n        }"
   }
  ]
 },
 {
  "path": "events/lcr_starbase.txt",
  "base": "missing",
  "after": "1733c0cfbbefa36975a1ce5d609f360d51446bd703802be57a1e321f3c2c29eb",
  "ops": [
   {
    "start": 1,
    "end": 0,
    "txt": "namespace = lcrbase\n\n# Country scope. No fleet reference survives the handoff.\ncountry_event = {\n id = lcrbase.1\n hide_window = yes\n is_triggered_only = yes\n trigger = {\n  OR = {\n   is_country_type = swarm\n   is_country_type = ai_empire\n   is_country_type = extradimensional\n   is_country_type = extradimensional_2\n   is_country_type = extradimensional_3\n  }\n  exists = event_target:starbase_system\n  event_target:starbase_system = {\n   NOR = {\n    exists = starbase\n    has_star_flag = lcr_main_clearing\n    has_star_flag = lcr_placing\n    has_star_flag = nomad_settling_in_progress\n    any_starbase_in_system = { is_space_citadel = yes }\n    any_ship_in_system = { is_space_citadel_ship_size = yes }\n    AND = { exists = space_owner space_owner = { NOT = { is_same_value = root } } }\n    any_system_planet = {\n     OR = {\n      is_under_colonization = yes\n      AND = { exists = owner owner = { NOT = { is_same_value = root } } }\n      AND = { is_colony = yes NOT = { exists = owner } }\n      AND = {\n       root = { is_country_type = swarm }\n       OR = {\n        AND = { is_planet_class = pc_infested OR = { is_colony = no NOT = { exists = owner } } }\n        AND = { is_colony = yes NOT = { is_planet_class = pc_infested } }\n       }\n      }\n     }\n    }\n   }\n  }\n }\n immediate = {\n  event_target:starbase_system = {\n   # Serialize duplicate notifications while the new station becomes visible.\n   set_timed_star_flag = { flag = lcr_placing days = 1 }\n   if = {\n    limit = { root = { is_country_type = swarm } }\n    create_starbase = { size = starbase_swarm owner = root }\n    if = {\n     limit = { NOT = { any_system_ambient_object = { has_ambient_object_flag = swarm_system_effect } } }\n     star = { create_ambient_object = { type = \"swarm_1\" location = this } }\n     last_created_ambient_object = {\n      set_ambient_object_flag = swarm_system_effect\n      set_location = { target = prev distance = 0 angle = random }\n     }\n    }\n   }\n   else_if = {\n    limit = { root = { is_country_type = ai_empire } }\n    create_starbase = { size = starbase_ai owner = root }\n    if = {\n     limit = { NOT = { any_system_ambient_object = { has_ambient_object_flag = contingency_system_effect } } }\n     star = { create_ambient_object = { type = \"contingency_1\" location = this } }\n     last_created_ambient_object = {\n      set_ambient_object_flag = contingency_system_effect\n      set_location = { target = prev distance = 0 angle = random }\n     }\n    }\n   }\n   else = {\n    create_starbase = { size = starbase_exd_0 owner = root }\n    root = { country_event = { id = lcrbase.4 days = 1 } }\n   }\n   if = {\n    limit = { has_star_flag = lcr_replace_orbitals }\n    every_system_planet = {\n     limit = { has_orbital_station = yes }\n     orbital_station = { dismantle = yes }\n    }\n    remove_star_flag = lcr_replace_orbitals\n   }\n  }\n }\n}\n\n# Fallback for builds that report a citadel kill as a ship kill.\ncountry_event = {\n id = lcrbase.3\n hide_window = yes\n is_triggered_only = yes\n trigger = {\n  OR = {\n   is_country_type = swarm\n   is_country_type = ai_empire\n   is_country_type = extradimensional\n   is_country_type = extradimensional_2\n   is_country_type = extradimensional_3\n  }\n  exists = fromfromfrom\n  fromfromfrom = { is_space_citadel_ship_size = yes exists = solar_system }\n }\n immediate = {\n  fromfromfrom = { solar_system = { save_event_target_as = starbase_system } }\n  country_event = { id = lcrbase.1 days = 5 }\n }\n}\n\n# Bind the vanilla anchor and visual events to the new station itself.\ncountry_event = {\n id = lcrbase.4\n hide_window = yes\n is_triggered_only = yes\n trigger = { exists = event_target:starbase_system }\n immediate = {\n  event_target:starbase_system = {\n   random_ship_in_system = {\n    limit = { is_ship_size = starbase_exd_0 owner = { is_same_value = root } }\n    ship_event = { id = crisis.1300 }\n    ship_event = { id = crisis.1310 }\n   }\n  }\n }\n}"
   }
  ]
 },
 {
  "path": "common/on_actions/lcr_starbase.txt",
  "base": "missing",
  "after": "a87148664b72e49735dfd5bcf4ab30a381c4371a07be95e2aa1d68cd2d3a1e2d",
  "ops": [
   {
    "start": 1,
    "end": 0,
    "txt": "on_ship_destroyed_perp = { events = { lcrbase.3 } }"
   }
  ]
 }
]
'@
$enc=New-Object Text.UTF8Encoding($false,$true)
$sha=[Security.Cryptography.SHA256]::Create()
function Get-LcrBytesHash([byte[]]$bytes){return [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-','')}
function Get-LcrHash([string]$path){
 if(![IO.File]::Exists($path)){return 'missing'}
 return Get-LcrBytesHash ([IO.File]::ReadAllBytes($path))
}
$plans=@()
foreach($group in ($spec | Group-Object -Property path)){
 $rel=$group.Name
 $path=Join-Path $root $rel
 if(!(Test-Path -LiteralPath ([IO.Path]::GetDirectoryName($path)) -PathType Container)){throw "Missing directory for $rel"}
 if((Test-Path -LiteralPath $path) -and ![IO.File]::Exists($path)){throw "File expected: $rel"}
 $actual=Get-LcrHash $path
 $entry=@($group.Group | Where-Object {$_.base -eq $actual -or $_.after -eq $actual})
 if($entry.Count -ne 1){throw "Unsupported or modified file: $rel ($actual). No changes made."}
 $rule=$entry[0]
 $installed=($actual -eq $rule.after)
 $new=($rule.base -eq 'missing')
 $bak=Join-Path $root ('LCR-010-'+[IO.Path]::GetFileName($path)+'-'+$rule.base.Substring(0,[Math]::Min(12,$rule.base.Length))+'.bak')
 if(!$new -and ($installed -or (Test-Path -LiteralPath $bak)) -and (Get-LcrHash $bak) -ne $rule.base){throw "Backup missing or changed: $bak"}
 $state=if($installed){'Patched'}else{'Baseline'}
 Write-Host "$state  $rel"
 if($mode -eq '3' -or ($mode -eq '1' -and $installed) -or ($mode -eq '2' -and !$installed)){continue}
 $before=$null
 if($actual -ne 'missing'){$before=[IO.File]::ReadAllBytes($path)}
 $after=$null
 $expected=$rule.base
 if($mode -eq '1'){
  $expected=$rule.after
  $list=New-Object 'System.Collections.Generic.List[string]'
  if(!$new){$list.AddRange([string[]]$enc.GetString($before).Split([char]10))}
  foreach($edit in $rule.ops){
   $idx=[int]$edit.start-1
   $n=[int]$edit.end-$idx
   if($n -gt 0){$list.RemoveRange($idx,$n)}
   if($edit.txt){$list.Insert($idx,$edit.txt)}
  }
  if($new){$list.Add('')}
  $after=$enc.GetBytes(($list -join [char]10))
 }elseif(!$new){$after=[IO.File]::ReadAllBytes($bak)}
 if($expected -ne 'missing' -and (Get-LcrBytesHash $after) -ne $expected){throw "Generated content mismatch: $rel"}
 $plans+=[pscustomobject]@{Path=$path;Bak=$bak;Old=$actual;New=$expected;Before=$before;After=$after;Added=$new}
}
if($mode -eq '3'){return}
if(!$plans.Count){Write-Host 'Already in requested state.';return}
function Set-LcrFile($path,$bytes,$current){
 if((Get-LcrHash $path) -ne $current){throw "File changed during operation: $path"}
 if($null -eq $bytes){[IO.File]::Delete($path);return}
 $tmp=Join-Path $root ([IO.Path]::GetRandomFileName())
 try{
  [IO.File]::WriteAllBytes($tmp,$bytes)
  if($current -eq 'missing'){[IO.File]::Move($tmp,$path)}
  else{[IO.File]::Replace($tmp,$path,($tmp+'.prev'))}
 }finally{
  if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}
  if([IO.File]::Exists($tmp+'.prev') -and (Get-LcrHash $path) -eq (Get-LcrBytesHash $bytes)){[IO.File]::Delete($tmp+'.prev')}
 }
}
if($mode -eq '1'){
 foreach($p in $plans){
  if(!$p.Added){
   if(![IO.File]::Exists($p.Bak)){[IO.File]::Copy($p.Path,$p.Bak)}
   if((Get-LcrHash $p.Bak) -ne $p.Old){throw "Backup verification failed: $($p.Bak)"}
  }
 }
}
$done=@()
try{
 foreach($p in $plans){
  Set-LcrFile $p.Path $p.After $p.Old
  $done=@($p)+$done
  if((Get-LcrHash $p.Path) -ne $p.New){throw "Verification failed: $($p.Path)"}
 }
}catch{
 $reason=$_.Exception.Message
 foreach($p in $done){
  try{Set-LcrFile $p.Path $p.Before $p.New}catch{Write-Warning "Inspect $($p.Path) and retained backup $($p.Bak)"}
 }
 throw $reason
}
Write-Host 'Verified. Keep the BAT and LCR-010 backups in this folder.'


