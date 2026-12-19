"""Execute the census's scope/variable flow; engine loading is a separate check."""
from pathlib import Path
import unittest
import re
from test_contingency_approach import parse, get

BASE = Path(__file__).resolve().parents[1] / 'mod/scar_bugfixes'
EVENTS = {get(v, 'id'): v for k, v in parse((BASE / 'events/ctcensus.txt').read_text()) if k in ('event', 'country_event')}

def event_block(text, ident):
    text = re.sub(r'#[^\n]*', '', text)
    m = re.search(r'(?m)^(?:carrier_|country_)?event\s*=\s*\{\s*id\s*=\s*' + re.escape(ident) + r'\b', text)
    assert m, ident
    a = m.start(); b = text.index('{', a) + 1; depth = 1
    while depth:
        depth += (text[b] == '{') - (text[b] == '}'); b += 1
    return parse(text[a:b])[0][1]

def country(kind='default', chain=True, count=1697, colonies=None):
    c = dict(kind=kind, chain=chain, count=count, variables={}, colonies=colonies or [])
    for p in c['colonies']:
        p['owner'] = c
        if p.get('controlled', True):
            p['controller'] = c
    return c

class Census:
    def __init__(self, countries):
        self.countries = countries
        self.root = next(c for c in countries if c['chain'])

    def test(self, block, scope, prev=None):
        for k, v in block:
            if k == 'has_event_chain': ok = scope['chain']
            elif k == 'is_country_type': ok = scope['kind'] == v
            elif k == 'is_planet_class': ok = scope.get('class', 'pc_continental') == v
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
        for k, v in block:
            if k == 'limit': continue
            if k in ('set_variable', 'change_variable'):
                key = get(v, 'which'); value = self.value(get(v, 'value'), scope, prev)
                scope['variables'][key] = value + (scope['variables'].get(key, 0) if k == 'change_variable' else 0)
            elif k == 'clear_variable': scope['variables'].pop(v, None)
            elif k == 'every_country':
                for c in self.countries:
                    if self.test(get(v, 'limit', []), c, scope): self.run(v, c, scope)
            elif k == 'root': self.run(v, self.root, scope)
            elif k == 'export_trigger_value_to_variable':
                assert get(v, 'trigger') == 'count_owned_colony'
                limits = get(get(v, 'parameters'), 'limit')
                scope['variables'][get(v, 'variable')] = sum(self.test(limits, p, scope) for p in scope['colonies'])
            elif k == 'reset_event_chain_counter': scope['count'] = 0
            elif k == 'add_event_chain_counter': scope['count'] += self.value(get(v, 'amount'), scope, prev)
            else: raise AssertionError((k, v))

    def pulse(self):
        self.run(get(EVENTS['ctcensus.2'], 'immediate'), self.root)

class TestCensus(unittest.TestCase):
    def test_corrupt_counters_converge_and_repeat_is_idempotent(self):
        a, b = country(), country(count=-50)
        ai = country('ai_empire', False, colonies=[{}, {}, {'class': 'pc_ai'}])
        sim = Census([a, b, ai]); sim.pulse(); sim.pulse()
        self.assertEqual((a['count'], b['count']), (2, 2))

    def test_unconverted_colony_and_hostile_occupation_are_excluded(self):
        a = country(colonies=[{}])
        a['colonies'][0]['controller'] = country('ai_empire', False)
        occupied = {'controlled': False, 'controller': a}
        ai = country('ai_empire', False, colonies=[occupied, {'class': 'pc_habitat'}])
        Census([a, ai]).pulse()
        self.assertEqual(a['count'], 1)

    def test_multiple_contingencies_share_one_snapshot(self):
        a = country()
        ai = [country('ai_empire', False, colonies=[{}]), country('ai_empire', False, colonies=[{}, {}])]
        Census([a] + ai).pulse()
        self.assertEqual(a['count'], 3)
        self.assertTrue(all('ctcensus_owned' not in c['variables'] for c in ai))

    def test_last_colony_and_last_country_disappear(self):
        a = country(); ai = country('ai_empire', False, colonies=[{}]); sim = Census([a, ai])
        sim.pulse(); ai['colonies'] = []; sim.pulse()
        self.assertEqual(a['count'], 0)
        a['count'] = 1697; sim.countries.remove(ai); sim.pulse()
        self.assertEqual(a['count'], 0)

    def test_monthly_dispatch_and_old_increment_removal(self):
        actions = parse((BASE / 'common/on_actions/ctcensus.txt').read_text())
        # The census starts once from the global pulse, not once per country.
        self.assertEqual(actions[0][0], 'on_monthly_pulse')
        dispatch = get(get(EVENTS['ctcensus.1'], 'immediate'), 'random_country')
        self.assertEqual(get(get(dispatch, 'country_event'), 'id'), 'ctcensus.2')
        overrides = (BASE / 'events/00_scar_bugfixes_overrides.txt').read_text()
        for ident in ('crisis.2042', 'crisis.2044'):
            self.assertNotIn('add_event_chain_counter', repr(event_block(overrides, ident)))

if __name__ == '__main__': unittest.main()
