from pathlib import Path
import unittest
from test_contingency_approach import parse, get

BASE = Path(__file__).resolve().parents[1] / 'mod/scar_ai'

def flatten(block):
    for k, v in block:
        yield k, v
        if isinstance(v, list):
            yield from flatten(v)

class TransportSchedule(unittest.TestCase):
    def test_daily_paths_and_monthly_idle_gate(self):
        for prefix in ('psarmy', 'ctga'):
            with self.subTest(prefix=prefix):
                events = {get(v,'id'):v for k,v in parse((BASE/f'events/{prefix}.txt').read_text()) if k in ('event','fleet_event')}
                triggers = dict(parse((BASE/f'common/scripted_triggers/{prefix}.txt').read_text()))
                daily = events[prefix+'.3']
                pairs = list(flatten(daily))
                self.assertNotIn('auto_follow_fleet', [k for k,v in pairs])
                self.assertEqual([v for k,v in pairs if k=='set_fleet_stance'], ['aggressive'])
                self.assertTrue(any(k=='fleet_event' and get(v,'id')==prefix+'.3' and get(v,'days')=='1' for k,v in pairs))
                monthly = events[prefix+'.4']
                self.assertEqual(get(get(monthly,'trigger'),prefix+'_idle_transport'),'yes' if prefix=='ctga' else None)
                for eid,e in events.items():
                    calls = [get(v,'id') for k,v in flatten(e) if k=='fleet_event']
                    self.assertEqual(prefix+'.4' in calls, eid==prefix+'.1')
                if prefix == 'ctga':
                    gate = triggers[prefix+'_idle_transport']
                    blocked = [v for k,v in get(gate,'NOR')]
                    for order in ('land_armies_order','follow_order','move_to_system_point_order','orbit_planet_order','jumpdrive_order'):
                        self.assertIn(order,blocked)
                    self.assertNotIn('aggressive_stance_fleet_order',blocked)
                else:
                    gate = get(monthly,'trigger')
                    self.assertEqual(get(gate,'is_in_combat'),'no')
                    self.assertEqual(get(gate,'is_disabled'),'no')
                    immediate=get(monthly,'immediate')
                    local=get(immediate,'if')
                    self.assertIsNone(get(local,'clear_orders'))
                    colony_branch=get(local,'if')
                    colony_gate=get(get(get(colony_branch,'limit'),'solar_system'),'any_system_planet')
                    self.assertEqual(get(colony_gate,'psarmy_colony'),'yes')
                    self.assertEqual(get(colony_branch,'clear_orders'),'yes')
                    self.assertEqual(get(colony_branch,'remove_auto_move_target'),'yes')
                    self.assertIsNone(get(local,'else'))
                    self.assertFalse(any(k=='auto_follow_fleet' for k,v in flatten(local)))
                    remote=get(immediate,'else')
                    self.assertTrue(any(k=='closest_system' for k,v in flatten(remote)))
                    self.assertTrue(any(k=='auto_follow_fleet' for k,v in flatten(remote)))
                self.assertNotIn(prefix+'_clear_system',triggers)

    def test_daily_preserves_orders_except_merge_or_first_colony_entry(self):
        for prefix in ('psarmy','ctga'):
            events={get(v,'id'):v for k,v in parse((BASE/f'events/{prefix}.txt').read_text()) if k in ('event','fleet_event')}
            for combat,disabled,colony,landing,orders in [
                (True,False,True,False,['land_armies_order']),
                (False,True,True,False,['land_armies_order']),
                (False,False,True,False,['land_armies_order']),
                (False,False,True,True,['follow_order']),
                (False,False,False,False,['follow_order']),
                (False,False,False,False,['merge_fleet_order']),
            ]:
                with self.subTest(prefix=prefix,combat=combat,disabled=disabled,orders=orders):
                    original=list(orders); state={'orders':list(orders),'flags':{prefix+'_landing'} if landing else set(),'stance':'passive'}
                    def cond(block):
                        for k,v in block:
                            if k=='NOT': ok=not cond(v)
                            elif k=='is_in_combat': ok=combat==(v=='yes')
                            elif k=='is_disabled': ok=disabled==(v=='yes')
                            elif k=='has_fleet_order': ok=v in state['orders']
                            elif k=='has_fleet_flag': ok=v in state['flags']
                            elif k=='solar_system': ok=colony
                            else: raise AssertionError(k)
                            if not ok:return False
                        return True
                    def run(block):
                        branch=False
                        for k,v in block:
                            if k=='if':
                                branch=cond(get(v,'limit',[]))
                                if branch:run([(a,b) for a,b in v if a!='limit'])
                            elif k=='else':
                                if not branch:run(v)
                            elif k=='set_fleet_flag':state['flags'].add(v)
                            elif k=='remove_fleet_flag':state['flags'].discard(v)
                            elif k=='clear_orders':state['orders']=[]
                            elif k=='set_fleet_stance':state['stance']=v
                            elif k in ('set_timed_fleet_flag','clear_fleet_actions','remove_auto_move_target','fleet_event'):pass
                            else:raise AssertionError(k)
                    run(get(events[prefix+'.3'],'immediate'))
                    self.assertEqual(state['orders'],[] if original==['merge_fleet_order'] else original)
                    self.assertEqual(state['stance'],'passive' if combat or disabled else 'aggressive')

if __name__ == '__main__':unittest.main()
