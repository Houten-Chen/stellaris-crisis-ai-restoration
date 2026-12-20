"""Execute the recovery script's selection, scopes and monthly counter flow.

The existing native destroy effect is modeled only at its documented boundary;
engine callbacks and UI notifications still require live validation.
"""
from pathlib import Path
import unittest
from test_contingency_approach import parse, get

BASE = Path(__file__).resolve().parents[1] / 'mod/scar_bugfixes'
EVENTS = {get(v, 'id'): v for k, v in parse((BASE / 'events/cthub.txt').read_text()) if isinstance(v, list)}
TRIGGERS = dict(parse((BASE / 'common/scripted_triggers/cthub.txt').read_text()))


def planet(number=1, cls='pc_ai', owner='ai_empire', controller='ai_empire', flags=()):
    return dict(kind='planet', cls=cls,
                flags=set(flags) | ({f'machine_world_{number}'} if number else set()),
                owner=dict(kind=owner) if owner else None,
                controller=dict(kind=controller) if controller else None)


class Sim:
    def __init__(self, planets, losses=0, active=True, ai=True):
        self.planets = planets
        self.active = active
        self.losses = losses
        self.calls = []
        self.hearts = 0
        self.targets = {}
        self.player = dict(kind='default', chain=True, variables={}, count=1669)
        self.observer = dict(kind='default', chain=True, variables={}, count=-12)
        self.countries = [self.player, self.observer]
        if ai:
            self.countries.append(dict(kind='ai_empire', chain=False, variables={}))
        self.root = {}

    def test(self, block, scope):
        return all(self.one(k, v, scope) for k, v in block)

    def one(self, k, v, scope):
        if k in TRIGGERS: return self.test(TRIGGERS[k], scope) == (v == 'yes')
        if k == 'OR': return any(self.one(n, x, scope) for n, x in v)
        if k == 'AND': return self.test(v, scope)
        if k == 'NOT': return not self.test(v, scope)
        if k == 'has_global_flag':
            assert v == 'ai_invasion_ongoing'
            return self.active
        if k in ('has_planet_flag', 'has_carrier_flag'): return v in scope.get('flags', set())
        if k == 'is_planet_class': return scope.get('cls') == v
        if k == 'is_country_type': return scope.get('kind') == v
        if k == 'has_event_chain': return scope.get('chain', False)
        if k == 'exists': return scope.get(v) is not None
        if k in ('owner', 'controller'): return scope.get(k) is not None and self.test(v, scope[k])
        if k == 'any_country': return any(self.test(v, c) for c in self.countries)
        raise AssertionError((k, v))

    def event(self, ident, scope):
        old = self.root
        self.root = scope
        try:
            e = EVENTS[ident]
            if self.test(get(e, 'trigger', []), scope): self.do(get(e, 'immediate'), scope)
        finally:
            self.root = old

    def do(self, block, scope):
        for k, v in block:
            if k == 'limit': continue
            if k == 'if':
                if self.test(get(v, 'limit'), scope): self.do(v, scope)
            elif k in ('every_galaxy_planet', 'every_country', 'random_country'):
                pool = self.planets if k == 'every_galaxy_planet' else self.countries
                # Reevaluate limits per object, as in the game's iterators.
                for item in list(pool):
                    if self.test(get(v, 'limit', []), item):
                        self.do(v, item)
                        if k == 'random_country': break
            elif k in ('carrier_event', 'country_event'): self.event(get(v, 'id'), scope)
            elif k == 'save_event_target_as': self.targets[v] = scope
            elif k == 'root': self.do(v, self.root)
            elif k in ('set_variable', 'change_variable'):
                key, val = get(v, 'which'), int(get(v, 'value'))
                scope['variables'][key] = val + (scope['variables'].get(key, 0) if k == 'change_variable' else 0)
            elif k == 'remove_carrier_flag': scope['flags'].discard(v)
            elif k == 'reset_event_chain_counter': scope['count'] = 0
            elif k == 'add_event_chain_counter':
                self.assert_target_counter(v)
                scope['count'] += self.root['variables']['cthub_active']
            elif k == 'destroy_machine_world':
                assert self.targets['AI_crisis']['kind'] == 'ai_empire'
                assert 'destroyed_by_colossus' not in scope['flags']
                self.calls.append(scope)
                scope.update(cls='pc_broken', owner=None, controller=None)
                self.losses += 1
                if self.losses == 4:
                    self.hearts += 1
                    self.planets.append(planet(0, flags=['machine_lair']))
            else: raise AssertionError((k, v))

    @staticmethod
    def assert_target_counter(v):
        assert get(v, 'counter') == 'active_machine_worlds'
        assert get(v, 'amount') == 'root.cthub_active'

    def pulse(self): self.event('cthub.1', {})


class TestHubs(unittest.TestCase):
    def test_operational_cores_untouched_and_counter_corrected(self):
        s = Sim([planet(i) for i in range(1, 5)])
        s.pulse(); s.pulse()
        self.assertEqual(s.calls, [])
        self.assertEqual((s.player['count'], s.observer['count']), (4, 4))

    def test_shrouded_fourth_core_reveals_heart_once(self):
        s = Sim([planet(i, 'pc_broken') for i in range(1, 4)] + [planet(4, 'pc_shrouded', None, None)], 3)
        s.pulse()
        self.assertEqual((s.losses, s.hearts, len(s.calls), s.player['count']), (4, 1, 1, 1))
        self.assertEqual(s.planets[3]['cls'], 'pc_broken')
        for _ in range(12): s.pulse()
        self.assertEqual((s.losses, s.hearts, len(s.calls), s.player['count']), (4, 1, 1, 1))

    def test_every_vanilla_remnant_is_normal(self):
        for cls in ('pc_broken', 'pc_shattered', 'pc_shattered_2', 'pc_shielded'):
            with self.subTest(cls=cls):
                s = Sim([planet(1, cls, None, None)], 1)
                s.pulse()
                self.assertEqual(s.calls, [])
                self.assertEqual(s.player['count'], 0)

    def test_toxic_colossus_remnant_is_normal_but_unexplained_conversion_is_not(self):
        p = planet(1, 'pc_toxic', None, None, ['destroyed_by_colossus'])
        s = Sim([p], 1); s.pulse()
        self.assertEqual(s.calls, [])
        p['flags'].clear(); p['flags'].add('machine_world_1'); s.pulse()
        self.assertEqual(len(s.calls), 1)

    def test_stale_colossus_flag_cannot_cause_monthly_repeat(self):
        s = Sim([planet(1, 'pc_shrouded', None, None, ['destroyed_by_colossus'])])
        s.pulse(); s.pulse()
        self.assertEqual((s.losses, len(s.calls)), (1, 1))

    def test_multiple_anomalies_are_each_repaired_once(self):
        s = Sim([planet(i, 'pc_shrouded', None, None) for i in range(1, 5)])
        s.pulse(); s.pulse()
        self.assertEqual((s.losses, s.hearts, len(s.calls)), (4, 1, 4))

    def test_foreign_or_missing_owner_or_controller_is_abnormal(self):
        for owner, controller in ((None, None), ('default', 'default'), ('ai_empire', 'default'), ('ai_empire', None)):
            with self.subTest(owner=owner, controller=controller):
                s = Sim([planet(owner=owner, controller=controller)])
                s.pulse(); s.pulse()
                self.assertEqual(len(s.calls), 1)

    def test_inactive_preselected_planets_are_not_destroyed(self):
        s = Sim([planet(1, 'pc_barren', None, None)], active=False)
        s.pulse(); self.assertEqual(s.calls, [])
        self.assertEqual(s.player['count'], 0)

    def test_missing_crisis_country_prevents_native_call(self):
        s = Sim([planet(1, 'pc_shrouded', None, None)], ai=False)
        s.pulse(); self.assertEqual(s.calls, [])

    def test_non_core_planets_are_ignored(self):
        s = Sim([planet(0, 'pc_shrouded', None, None), planet(0)])
        s.pulse(); self.assertEqual(s.calls, [])
        self.assertEqual(s.player['count'], 0)

    def test_heart_counts_but_is_never_repaired(self):
        p = planet(0, flags=['machine_lair'])
        s = Sim([p], 4); s.pulse()
        self.assertEqual(s.player['count'], 1)
        p['cls'] = 'pc_shrouded'; s.pulse()
        self.assertEqual(s.player['count'], 0)
        self.assertEqual(s.calls, [])

    def test_missing_removed_core_does_not_block_other_repairs(self):
        s = Sim([planet(4, 'pc_shrouded', None, None)], 3)
        s.pulse()
        self.assertEqual((s.losses, s.hearts), (4, 1))

    def test_native_or_queued_repair_rechecks_current_state(self):
        p = planet(1, 'pc_shrouded', None, None)
        s = Sim([p]); s.event('cthub.2', p); s.event('cthub.2', p)
        self.assertEqual(len(s.calls), 1)

    def test_no_receipt_or_native_override(self):
        text = (BASE / 'events/cthub.txt').read_text()
        self.assertNotIn('set_planet_flag', text)
        self.assertNotIn('machine_worlds_destroyed', text)
        self.assertFalse((BASE / 'common/scripted_effects/zz_scar_cthub.txt').exists())
        self.assertIn('on_monthly_pulse', (BASE / 'common/on_actions/cthub.txt').read_text())


if __name__ == '__main__': unittest.main()
