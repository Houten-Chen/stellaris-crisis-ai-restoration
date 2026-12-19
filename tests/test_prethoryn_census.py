"""Execute the census's scope/variable flow; engine loading is a separate check."""
from pathlib import Path
import unittest
import re
from test_contingency_approach import parse, get

BASE = Path(__file__).resolve().parents[1] / 'mod/scar_bugfixes'
EVENTS = {get(v, 'id'): v for k, v in parse((BASE / 'events/pscensus.txt').read_text()) if k in ('event', 'country_event', 'carrier_event')}

def event_block(text, ident):
    text = re.sub(r'#[^\n]*', '', text)
    m = re.search(r'(?m)^(?:carrier_|country_|system_)?event\s*=\s*\{\s*id\s*=\s*' + re.escape(ident) + r'\b', text)
    assert m, ident
    a = m.start(); b = text.index('{', a) + 1; depth = 1
    while depth:
        depth += (text[b] == '{') - (text[b] == '}'); b += 1
    return parse(text[a:b])[0][1]

def country(kind='default', chain=True, count=1697, colonies=None):
    c = dict(kind=kind, chain=chain, count=count, destroyed=0, variables={}, colonies=colonies or [])
    for p in c['colonies']:
        p.setdefault('variables', {}); p.setdefault('flags', set()); p.setdefault('colony', True)
        p['owner'] = c
        if p.get('controlled', True):
            p['controller'] = c
    return c

class Census:
    def __init__(self, countries):
        self.countries = countries
        self.root = next(c for c in countries if c['chain'])
        self.planets = [p for c in countries for p in c['colonies']]

    def test(self, block, scope, prev=None):
        for k, v in block:
            if k == 'has_event_chain': ok = scope['chain']
            elif k == 'is_country_type': ok = scope['kind'] == v
            elif k == 'is_planet_class': ok = scope.get('class', 'pc_infested') == v
            elif k == 'is_colony': ok = scope.get('colony', False) == (v == 'yes')
            elif k == 'is_variable_set': ok = v in scope['variables']
            elif k == 'has_planet_flag': ok = v in scope['flags']
            elif k == 'owner': ok = self.test(v, scope['owner'], scope)
            elif k == 'OR': ok = any(self.test([(a,b)], scope, prev) for a,b in v)
            elif k == 'AND': ok = self.test(v, scope, prev)
            elif k == 'exists': ok = v in scope
            elif k == 'NOT': ok = not self.test(v, scope, prev)
            elif k == 'controller': ok = self.test(v, scope['controller'], scope)
            elif k == 'is_same_value':
                assert v == 'prev.owner'
                ok = scope is prev['owner']
            else: raise AssertionError((k, v))
            if not ok: return False
        return True

    def value(self, v, scope, prev):
        if v.lstrip('-').isdigit(): return int(v)
        if v.startswith('root.'): return self.root['variables'][v.split('.')[1]]
        if v.startswith('prev.'): return prev['variables'][v.split('.')[1]]
        return scope['variables'][v]

    def run(self, block, scope, prev=None):
        taken = False
        for k, v in block:
            if k in ('if', 'else_if', 'else'):
                if k == 'if': taken = False
                if not taken and self.test(get(v, 'limit', []), scope, prev):
                    taken = True; self.run(v, scope, prev)
                continue
            if k == 'limit': continue
            if k in ('set_variable', 'change_variable'):
                key = get(v, 'which'); value = self.value(get(v, 'value'), scope, prev)
                scope['variables'][key] = value + (scope['variables'].get(key, 0) if k == 'change_variable' else 0)
            elif k == 'clear_variable': scope['variables'].pop(v, None)
            elif k == 'every_country':
                for c in self.countries:
                    if self.test(get(v, 'limit', []), c, scope): self.run(v, c, scope)
            elif k == 'every_galaxy_planet':
                for p in self.planets: self.run(v, p, scope)
            elif k == 'carrier_event':
                event = EVENTS[get(v, 'id')]
                if self.test(get(event, 'trigger', []), scope, prev): self.run(get(event, 'immediate'), scope, prev)
            elif k == 'set_planet_flag': scope['flags'].add(v)
            elif k == 'remove_planet_flag': scope['flags'].discard(v)
            elif k == 'root': self.run(v, self.root, scope)
            elif k == 'export_trigger_value_to_variable':
                assert get(v, 'trigger') == 'count_owned_colony'
                limits = get(get(v, 'parameters'), 'limit')
                scope['variables'][get(v, 'variable')] = sum(self.test(limits, p, scope) for p in scope['colonies'] if p.get('colony',False))
            elif k == 'reset_event_chain_counter': scope['destroyed' if get(v,'counter') == 'infested_worlds_cleansed' else 'count'] = 0
            elif k == 'add_event_chain_counter': scope['destroyed' if get(v,'counter') == 'infested_worlds_cleansed' else 'count'] += self.value(get(v, 'amount'), scope, prev)
            else: raise AssertionError((k, v))

    def pulse(self):
        self.run(get(EVENTS['pscensus.2'], 'immediate'), self.root)

class TestCensus(unittest.TestCase):
    def test_corrupt_counters_converge_and_repeat_is_idempotent(self):
        a, b = country(), country(count=-50)
        ai = country('swarm', False, colonies=[{}, {}, {'class': 'pc_ai'}])
        sim = Census([a, b, ai]); sim.pulse(); sim.pulse()
        self.assertEqual((a['count'], b['count']), (2, 2))

    def test_unconverted_colony_and_hostile_occupation_are_excluded(self):
        a = country(colonies=[{}])
        a['colonies'][0]['controller'] = country('swarm', False)
        occupied = {'controlled': False, 'controller': a}
        ai = country('swarm', False, colonies=[occupied, {'class': 'pc_infested'}])
        Census([a, ai]).pulse()
        self.assertEqual(a['count'], 1)

    def test_multiple_contingencies_share_one_snapshot(self):
        a = country()
        ai = [country('swarm', False, colonies=[{}]), country('swarm', False, colonies=[{}, {}])]
        Census([a] + ai).pulse()
        self.assertEqual(a['count'], 3)
        self.assertTrue(all('pscensus_owned' not in c['variables'] for c in ai))

    def test_last_colony_and_last_country_disappear(self):
        a = country(); ai = country('swarm', False, colonies=[{}]); sim = Census([a, ai])
        sim.pulse(); ai['colonies'] = []; sim.pulse()
        self.assertEqual(a['count'], 0)
        a['count'] = 1697; sim.countries.remove(ai); sim.pulse()
        self.assertEqual(a['count'], 0)



    def test_monthly_entry_is_direct_and_old_dispatch_inert(self):
        actions = (BASE / 'common/on_actions/pscensus.txt').read_text()
        self.assertEqual(actions.strip(),'on_monthly_pulse = { events = { pscensus.1 } }')
        for ident in ['pscensus.3','pscensus.4','pscensus.5','pscensus.6']:
            self.assertEqual(get(EVENTS[ident],'immediate'),[])
        overrides = (BASE / 'events/00_scar_bugfixes_overrides.txt').read_text()
        self.assertEqual(get(event_block(overrides,'crisis.225'),'immediate'), [])
        self.assertNotIn('add_event_chain_counter', repr(event_block(overrides,'crisis.216')))
        self.assertNotIn('add_event_chain_counter', repr(event_block(overrides,'crisis.220')))

    def test_destruction_callbacks_deduplicate_and_monthly_persists(self):
        a=country(); ai=country('swarm',False,colonies=[{}]);sim=Census([a,ai]);p=ai['colonies'][0]
        sim.pulse()
        for _ in range(3):sim.run([('carrier_event',[('id','pscensus.4')])],p)
        p['colony']=False;ai['colonies']=[];p['class']='pc_barren';sim.pulse();sim.pulse()
        self.assertEqual((a['count'],a['destroyed']), (0,1))

    def test_reinfestation_opens_second_lifecycle(self):
        a=country(); ai=country('swarm',False,colonies=[{}]);sim=Census([a,ai]);p=ai['colonies'][0]
        sim.pulse();p['colony']=False;p['class']='pc_barren';sim.pulse()
        self.assertEqual(a['destroyed'],1)
        p['colony']=True;p['class']='pc_infested';sim.pulse()
        p['colony']=False;p['class']='pc_shattered';sim.pulse()
        self.assertEqual(a['destroyed'],2)

    def test_occupation_does_not_count_as_destruction(self):
        a=country();ai=country('swarm',False,colonies=[{}]);sim=Census([a,ai]);sim.pulse()
        ai['colonies'][0]['controller']=a;sim.pulse()
        self.assertEqual((a['count'],a['destroyed']),(0,0))

    def test_old_callback_ledger_is_not_imported(self):
        a=country();ai=country('swarm',False,colonies=[{}]);sim=Census([a,ai]);p=ai['colonies'][0]
        p['variables']['pscensus_losses']=12
        p['flags'].update({'pscensus_live','pscensus_loss_recorded','previously_infested'})
        sim.pulse();self.assertEqual((a['count'],a['destroyed']),(1,0))

    def test_conversion_callbacks_never_count_new_infestation_as_destroyed(self):
        a=country();ai=country('swarm',False,colonies=[{'class':'pc_continental'}]);sim=Census([a,ai]);p=ai['colonies'][0]
        sim.pulse()
        p['class']='pc_infested';p['colony']=False
        for ident in ['pscensus.3','pscensus.4','pscensus.5','pscensus.6']:
            sim.run([('carrier_event',[('id',ident)])],p)
        p['colony']=True;sim.pulse()
        self.assertEqual((a['count'],a['destroyed']),(1,0))

    def test_short_lived_infestation_between_snapshots_is_unobservable(self):
        a=country();ai=country('swarm',False,colonies=[{'class':'pc_continental'}]);sim=Census([a,ai]);p=ai['colonies'][0]
        sim.pulse();p['class']='pc_infested';p['colony']=False;p['class']='pc_barren';sim.pulse()
        self.assertEqual((a['count'],a['destroyed']),(0,0))

    def test_same_total_but_different_planets_detects_destruction(self):
        a=country();ai=country('swarm',False,colonies=[{}, {'class':'pc_continental'}]);sim=Census([a,ai])
        sim.pulse();ai['colonies'][0]['class']='pc_barren';ai['colonies'][0]['colony']=False
        ai['colonies'][1]['class']='pc_infested';sim.pulse()
        self.assertEqual((a['count'],a['destroyed']),(1,1))

    def test_owner_transfer_without_destruction_does_not_count(self):
        a=country();ai=country('swarm',False,colonies=[{}]);sim=Census([a,ai]);p=ai['colonies'][0]
        sim.pulse();p['owner']=a;p['controller']=a;ai['colonies']=[];a['colonies']=[p];sim.pulse()
        self.assertEqual((a['count'],a['destroyed']),(0,0))

if __name__ == '__main__': unittest.main()
