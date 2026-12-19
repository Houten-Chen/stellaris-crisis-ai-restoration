from pathlib import Path
import re
import unittest

BASE = Path(__file__).resolve().parents[1] / 'mod/scar_ai'

def parse(text):
    tokens = iter(re.findall(r'[^\s{}=<>]+|[{}=<>]', re.sub(r'#[^\n]*', '', text)))
    def block():
        result = []
        for key in tokens:
            if key == '}':
                return result
            operator, value = next(tokens), next(tokens)
            result.append((key, block() if value == '{' else value))
        return result
    return block()

def get(block, key, default=None):
    return next((value for name, value in block if name == key), default)

EVENTS = {get(v, 'id'): v for k, v in parse((BASE / 'events/ctgsiege.txt').read_text()) if k in ('fleet_event', 'event')}
TRIGGERS = dict(parse((BASE / 'common/scripted_triggers/ctgsiege.txt').read_text()))

class Sim:
    def __init__(self):
        self.flags = set()
        self.timed = {}
        self.worlds = {1, 2}
        self.pins = set()
        self.target = None
        self.orbit = None
        self.bombing = False
        self.locked = False
        self.combat = False
        self.disabled = False
        self.enabled = True
        self.space_targets = False
        self.garrison = False
        self.stance = 'aggressive'
        self.orders = []
        self.actions = []
        self.clears = 0
        self.scheduled = []
        self.lock_transitions = []

    def test(self, block, scope='fleet'):
        return all(self.one(k, v, scope) for k, v in block)

    def one(self, k, v, scope):
        if k == 'OR': return any(self.one(n, x, scope) for n, x in v)
        if k == 'AND': return self.test(v, scope)
        if k == 'NOT': return not self.test(v, scope)
        if k == 'has_fleet_flag': return v in self.flags
        if k == 'has_planet_flag': return (scope, v) in self.pins
        if k == 'has_fleet_order': return v in self.orders
        if k == 'is_in_combat': return self.combat == (v == 'yes')
        if k == 'is_disabled': return (self.disabled or self.locked) == (v == 'yes')
        if k == 'ctgsiege_enabled': return self.enabled == (v == 'yes')
        if k == 'ctgsiege_line': return (not self.garrison) == (v == 'yes')
        if k == 'ctgsiege_space_targets': return self.space_targets == (v == 'yes')
        if k == 'is_garrison': return self.garrison == (v == 'yes')
        if k == 'is_ship_class': return v == 'shipclass_military'
        if k == 'ctgsiege_colony': return (scope in self.worlds) == (v == 'yes')
        if k in TRIGGERS: return self.test(TRIGGERS[k], scope) == (v == 'yes')
        if k == 'exists': return self.target in self.worlds if v.startswith('event_target:') else True
        if k == 'solar_system': return self.test(v, 'system')
        if k == 'any_system_planet': return any(self.test(v, p) for p in self.worlds)
        if k == 'any_fleet_in_orbit': return self.orbit == scope and self.test(v, 'fleet')
        if k == 'has_orbital_bombardment': return (self.bombing and self.orbit == scope) == (v == 'yes')
        if k == 'event_target:ctgsiege_target': return self.target in self.worlds and self.test(v, self.target)
        if k == 'is_same_value': return scope == self.target if v.startswith('event_target:') else True
        if k == 'owner': return self.test(v, 'country')
        if k == 'is_country_type': return True
        raise AssertionError(('unmodeled predicate', k, v))

    def run(self, ident):
        event = EVENTS[ident]
        if self.test(get(event, 'trigger', [])):
            self.do(get(event, 'immediate', []))

    def do(self, block, scope='fleet'):
        taken = False
        for k, v in block:
            if k in ('if', 'else_if', 'else'):
                if k == 'if': taken = False
                if not taken and self.test(get(v, 'limit', []), scope):
                    taken = True
                    self.do(v, scope)
            elif k == 'limit': pass
            elif k == 'fleet_event':
                if get(v, 'days'): self.scheduled.append((get(v, 'id'), int(get(v, 'days'))))
                else: self.run(get(v, 'id'))
            elif k == 'set_fleet_flag': self.flags.add(v)
            elif k == 'remove_fleet_flag':
                self.flags.discard(v)
                self.timed.pop(v, None)
            elif k == 'set_timed_fleet_flag':
                self.flags.add(get(v, 'flag'))
                self.timed[get(v, 'flag')] = int(get(v, 'days'))
            elif k == 'set_event_locked':
                if v == 'yes':
                    assert self.orbit in self.worlds and self.bombing and not self.combat
                self.locked = v == 'yes'
                self.lock_transitions.append(self.locked)
            elif k == 'set_fleet_stance': self.stance = v
            elif k == 'set_fleet_bombardment_stance': pass
            elif k == 'clear_orders':
                assert not self.combat
                self.orders = []
            elif k == 'clear_fleet_actions':
                assert not self.combat
                self.actions = []
                self.orbit = None
                self.clears += 1
                self.run('ctgsiege.9')  # cleanup-triggered orbit callback must be inert
            elif k == 'remove_auto_move_target': pass
            elif k == 'queue_actions':
                assert not self.locked and not self.combat
                self.actions = [('move_to', self.target), ('orbit_planet', self.target)]
                self.orders = ['move_to_system_point_order']
            elif k == 'solar_system': self.do(v, 'system')
            elif k == 'event_target:ctgsiege_target': self.do(v, self.target)
            elif k in ('every_system_planet', 'random_system_planet'):
                for p in sorted(self.worlds):
                    if self.test(get(v, 'limit', []), p):
                        self.do(v, p)
                        if k == 'random_system_planet': break
            elif k == 'save_event_target_as': self.target = scope
            elif k == 'set_timed_planet_flag': self.pins.add((scope, get(v, 'flag')))
            elif k == 'remove_planet_flag': self.pins.discard((scope, v))
            else: raise AssertionError(('unmodeled effect', k, v))

    def tick(self):
        for flag in list(self.timed):
            self.timed[flag] -= 3
            if self.timed[flag] <= 0:
                self.flags.discard(flag)
                del self.timed[flag]
        self.run('ctgsiege.2')

class Checks(unittest.TestCase):
    def approach(self):
        s = Sim();s.run('ctgsiege.1');return s

    def bombard(self):
        s = self.approach();s.tick();s.orbit = s.target;s.bombing = True;s.run('ctgsiege.9');return s

    def test_entry_never_locks_queued_movement(self):
        s = self.approach()
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')
        self.assertTrue(s.actions);self.assertEqual(s.scheduled, [('ctgsiege.2', 3)])

    def test_orbit_without_bombardment_does_not_lock(self):
        s = self.approach();s.tick();s.orbit = s.target;s.run('ctgsiege.9')
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'passive')
        s.bombing = True;s.tick();self.assertTrue(s.locked)

    def test_real_bombardment_retains_orders_even_when_lock_counts_as_disabled(self):
        s = self.bombard();n = s.clears
        for _ in range(50): s.tick()
        self.assertTrue(s.locked);self.assertEqual(s.clears, n);self.assertEqual(s.stance, 'passive')

    def test_legacy_stalled_lock_recovers_before_disabled_gate(self):
        s = Sim();s.flags = {'ctgsiege_active', 'ctgsiege_course', 'ctgsiege_watch'}
        s.pins = {(1, 'ctgsiege_pin@root')};s.locked = True;s.stance = 'passive'
        s.actions = [('orbit_planet', 1)];s.run('ctgsiege.2')
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')
        self.assertEqual(s.actions[0], ('move_to', 1));self.assertIn('ctgsiege_managed', s.flags)

    def test_long_approach_refreshes_without_locking_or_changing_destination(self):
        s = self.approach();target = s.target
        for _ in range(100):
            s.tick();self.assertFalse(s.locked);self.assertEqual(s.target, target)
        self.assertGreater(s.clears, 1)

    def test_dropped_order_is_not_preserved_by_course_flag(self):
        s = self.approach();n = s.clears;s.orders = [];s.tick()
        self.assertGreater(s.clears, n);self.assertTrue(s.orders);self.assertFalse(s.locked)

    def test_combat_does_not_clear_orders(self):
        s = self.bombard();s.combat = True;s.orders = ['combat'];n = s.clears;s.tick()
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')
        self.assertEqual(s.orders, ['combat']);self.assertEqual(s.clears, n)

    def test_last_colony_lost_during_combat_keeps_timer_until_safe_release(self):
        s = self.bombard();s.combat = True;s.worlds.clear();n = s.clears;s.tick()
        self.assertEqual(s.clears, n);self.assertIn('ctgsiege_active', s.flags)
        s.combat = False;s.tick();self.assertNotIn('ctgsiege_active', s.flags)
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')

    def test_colony_destroyed_or_friendly_retargets_without_approach_lock(self):
        s = self.bombard();s.worlds.remove(s.target);s.orbit = None;s.bombing = False;s.tick()
        self.assertEqual(s.target, 2);self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')

    def test_other_fleets_pins_survive_cleanup(self):
        s = self.bombard();s.pins.add((2, 'ctgsiege_pin@other'));s.run('ctgsiege.4')
        self.assertIn((2, 'ctgsiege_pin@other'), s.pins);self.assertFalse(s.locked)

    def test_leave_orbit_unlocks_then_reapproaches(self):
        s = self.bombard();s.orbit = None;s.bombing = False;s.orders = [];s.run('ctgsiege.9')
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')
        s.tick();self.assertTrue(s.orders)

    def test_disabled_fleet_does_not_receive_movement(self):
        s = Sim();s.disabled = True;s.run('ctgsiege.1')
        self.assertEqual(s.actions, []);self.assertFalse(s.locked)

    def test_release_mode_cleans_up(self):
        s = self.bombard();s.enabled = False;s.tick()
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive');self.assertFalse(s.actions)

    def test_orbit_hooks_do_not_duplicate_watch_timer(self):
        s = self.bombard();n = len(s.scheduled)
        for _ in range(10):s.run('ctgsiege.9')
        self.assertEqual(len(s.scheduled), n)

    def test_enemy_space_target_prevents_approach(self):
        s=Sim();s.space_targets=True;s.run('ctgsiege.1')
        self.assertFalse(s.locked);self.assertFalse(s.actions);self.assertEqual(s.stance,'aggressive')
    def test_new_space_target_releases_bombardment(self):
        s=self.bombard();s.space_targets=True;s.tick()
        self.assertFalse(s.locked);self.assertFalse(s.actions);self.assertEqual(s.stance,'aggressive')
        s.space_targets=False;s.tick();self.assertTrue(s.actions);self.assertFalse(s.locked)
    def test_garrison_is_released_and_excluded(self):
        s=self.bombard();s.garrison=True;s.run('ctgsiege.10')
        self.assertFalse(s.locked);self.assertEqual(s.stance,'aggressive');self.assertFalse(s.actions)
        s.run('ctgsiege.8');self.assertFalse(s.locked);self.assertEqual(s.stance,'aggressive')

if __name__ == '__main__': unittest.main()
