# Script-model regression tests; this does not emulate Stellaris engine behavior.
from pathlib import Path
import re,copy,unittest
R=Path(__file__).resolve().parents[1]
def parse(s):
 it=iter(re.findall(r'[^\s{}=]+|[{}=]',re.sub(r'#[^\n]*','',s)))
 def block():
  out=[]
  for k in it:
   if k=='}':return out
   assert next(it)=='='
   v=next(it);out.append((k,block() if v=='{' else v))
  return out
 return block()
def get(b,k,default=None):return next((v for n,v in b if n==k),default)
ev={get(v,'id'):v for k,v in parse((R/'mod/scar_ai/events/rox_siege.txt').read_text()) if k.endswith('event')}
tr=dict(parse((R/'mod/scar_ai/common/scripted_triggers/rox_siege.txt').read_text()))
class Sim:
 def __init__(self):
  self.flags={'rox_managed','rox_passive','rox_order_lock','rox_course','rox_brake'};self.planets=[{'rox_focus@root','rox_pin@root'}];self.orbit=True;self.colony=True;self.lock=True;self.combat=False;self.disabled=False;self.idle=True;self.stance='passive';self.actions=['orbit deleted target'];self.orders=['orbit'];self.auto=True;self.modifier=True;self.clears=0;self.scheduled=[];self.enabled=True
 def test(self,b,scope='fleet'):
  return all(self.one(k,v,scope) for k,v in b)
 def one(self,k,v,scope):
  if k=='OR':return any(self.one(a,x,scope) for a,x in v)
  if k=='AND':return self.test(v,scope)
  if k in ('NOT','NOR'):return not self.test(v,scope) if k=='NOT' else not any(self.one(a,x,scope) for a,x in v)
  if k=='has_fleet_flag':return v in self.flags
  if k=='has_planet_flag':return v in self.planets[scope]
  if k=='solar_system':return self.test(v,'system')
  if k=='any_system_planet':return any(self.test(v,i) for i in range(len(self.planets)))
  if k=='any_fleet_in_orbit':return self.orbit and self.test(v,'fleet')
  if k=='is_same_value':return True
  if k=='root':return self.test(v,'fleet')
  if k=='owner':return self.test(v,'country')
  if k=='exists':return True
  if k=='is_ship_class':return True
  if k=='has_modifier':return self.modifier
  if k=='rox_invader':return True
  if k=='rox_line_fleet':return v=='yes'
  if k=='rox_colony':return (self.colony and 'rox_retiring' not in self.planets[scope])==(v=='yes')
  if k=='rox_lock_enabled':return self.enabled==(v=='yes')
  if k=='has_orbital_bombardment':return (self.orbit and self.colony)==(v=='yes')
  if k in ('is_in_combat','is_disabled','is_fleet_idle'):
   return {'is_in_combat':self.combat,'is_disabled':self.disabled,'is_fleet_idle':self.idle}[k]==(v=='yes')
  if k in tr:return self.test(tr[k],scope)==(v=='yes')
  raise AssertionError(('unknown predicate',k))
 def run(self,id):
  b=ev[id]
  if self.test(get(b,'trigger',[])):self.do(get(b,'immediate',[]))
 def do(self,b,scope='fleet'):
  taken=False
  for k,v in b:
   if k in ('if','else_if','else'):
    if k=='if':taken=False
    if not taken and self.test(get(v,'limit',[]),scope):self.do(v,scope);taken=True
   elif k=='limit':pass
   elif k=='fleet_event':
    if get(v,'days'):self.scheduled.append((get(v,'id'),int(get(v,'days'))))
    else:self.run(get(v,'id'))
   elif k in ('set_fleet_flag','remove_fleet_flag'):(self.flags.add if k=='set_fleet_flag' else self.flags.discard)(v)
   elif k=='set_timed_fleet_flag':self.flags.add(get(v,'flag'))
   elif k=='set_event_locked':self.lock=v=='yes'
   elif k=='set_fleet_stance':self.stance=v
   elif k=='clear_orders':self.orders=[]
   elif k=='clear_fleet_actions':
    self.actions=[];self.orbit=False;self.clears+=1;self.run('roxsiege.12') # synchronous orbit callback must be inert
   elif k=='remove_auto_move_target':self.auto=False
   elif k=='solar_system':self.do(v,'system')
   elif k in ('every_system_planet','random_system_planet'):
    for i in range(len(self.planets)):
     if self.test(get(v,'limit',[]),i):
      self.do(v,i)
      if k=='random_system_planet':break
   elif k=='remove_planet_flag':self.planets[scope].discard(v)
   elif k=='set_timed_planet_flag':self.planets[scope].add(get(v,'flag'))
   elif k=='every_controlled_ship':
    if self.test(get(v,'limit',[]),'ship'):self.do(v,'ship')
   elif k=='remove_modifier':self.modifier=False
   else:raise AssertionError(('unknown effect',k))
class Checks(unittest.TestCase):
 def test_monthly_dispatches_to_fleet_scope_before_recovery(self):
  monthly=repr(ev['roxsiege.2'])
  self.assertIn('roxsiege.17',monthly)
  self.assertNotIn('rox_orphan_candidate',monthly)
  self.assertIn('rox_orphan_candidate',repr(get(ev['roxsiege.17'],'trigger')))
 def test_fleet_entry_schedules_recovery_then_clears(self):
  x=self.legacy();x.flags.clear();x.run('roxsiege.17')
  self.assertIn('rox_orphan_check',x.flags)
  self.assertIn(('roxsiege.16',5),x.scheduled)
  self.assertEqual(x.clears,0)
  x.run('roxsiege.16');self.assertEqual(x.clears,1)
 def test_cleanup_clears_actions_and_prevents_callback_reentry(self):
  x=Sim();x.run('roxsiege.14');self.assertFalse(x.lock);self.assertEqual(x.actions,[]);self.assertEqual(x.orders,[]);self.assertFalse(x.auto);self.assertFalse(x.modifier);self.assertEqual(x.stance,'aggressive');self.assertFalse(x.planets[0]);self.assertIn(('roxsiege.3',3),x.scheduled);x.run('roxsiege.14');self.assertEqual(x.clears,1)
 def test_combat_defers_cleanup(self):
  x=Sim();x.combat=True;x.run('roxsiege.14');self.assertEqual(x.clears,0);self.assertIn('rox_cleanup_pending',x.flags);self.assertIn(('roxsiege.14',5),x.scheduled);self.assertFalse(x.test(get(ev['roxsiege.12'],'trigger')));x.combat=False;x.run('roxsiege.14');self.assertEqual(x.clears,1);self.assertNotIn('rox_cleanup_pending',x.flags)
 def test_healthy_bombardment_preserved(self):
  x=Sim();x.run('roxsiege.12');self.assertEqual(x.clears,0);self.assertTrue(x.lock);self.assertEqual(x.stance,'passive')
 def test_other_fleet_target_flags_preserved(self):
  x=Sim();x.planets.append({'rox_pin@other','rox_focus@other'});x.run('roxsiege.14');self.assertEqual(x.planets[1],{'rox_pin@other','rox_focus@other'})
 def test_destroyed_target_cleanup(self):
  x=Sim();x.colony=False;x.orbit=False;x.run('roxsiege.12');self.assertEqual(x.clears,1)
 def test_managed_approach_keeps_valid_target(self):
  x=Sim();x.flags={'rox_managed','rox_course'};x.orbit=False;x.lock=False;x.run('roxsiege.12');self.assertEqual(x.clears,0)
 def test_managed_approach_lost_target(self):
  x=Sim();x.flags={'rox_managed','rox_course'};x.orbit=False;x.colony=False;x.lock=False;x.run('roxsiege.12');self.assertEqual(x.clears,1)
 def test_retiring_colony_is_not_eligible(self):
  x=Sim();x.planets[0].add('rox_retiring');self.assertFalse(x.one('rox_colony','yes',0))
 def legacy(self):
  x=Sim();x.flags={'rox_orphan_check'};x.orbit=False;x.colony=False;x.lock=False;x.stance='aggressive';return x
 def test_legacy_once_only(self):
  x=self.legacy();x.run('roxsiege.16');self.assertEqual(x.clears,1);self.assertEqual(x.stance,'aggressive');x.flags.add('rox_orphan_check');x.run('roxsiege.16');self.assertEqual(x.clears,1)
 def test_legacy_rechecks_eligibility(self):
  for k,v in [('idle',False),('combat',True),('disabled',True),('colony',True),('orbit',True)]:
   x=self.legacy();setattr(x,k,v);x.run('roxsiege.16');self.assertEqual(x.clears,0,k)
if __name__=='__main__':unittest.main()
