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

EVENTS = {get(v, 'id'): v for k, v in parse((BASE / 'events/pshold.txt').read_text()) if k in ('fleet_event', 'event')}
TRIGGERS = dict(parse((BASE / 'common/scripted_triggers/pshold.txt').read_text()))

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
        self.near = False
        self.strength = {1: 300, 2: 400}
        self.ground = set()
        self.variables = {}
        self.scope_stack = []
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
        if k == 'pshold_enabled': return self.enabled == (v == 'yes')
        if k == 'pshold_line': return v == 'yes'
        if k == 'pshold_near': return self.near == (v == 'yes')
        if k == 'pshold_strong': return (scope in self.worlds and self.strength[scope] > 200) == (v == 'yes')
        if k == 'has_ground_combat': return (scope in self.ground) == (v == 'yes')
        if k == 'star': return self.test(v, 0)
        if k == 'check_variable': return self.variables[(scope, get(v, 'which'))] == self.strength[scope]
        if k == 'pshold_space_targets': return self.space_targets == (v == 'yes')
        if k == 'is_garrison': return self.garrison == (v == 'yes')
        if k == 'is_ship_class': return v == 'shipclass_military'
        if k == 'pshold_colony': return (scope in self.worlds) == (v == 'yes')
        if k in TRIGGERS: return self.test(TRIGGERS[k], scope) == (v == 'yes')
        if k == 'exists': return self.target in self.worlds if v == 'event_target:pshold_target' else True
        if k == 'solar_system': return self.test(v, 'system')
        if k == 'any_system_planet': return any(self.test(v, p) for p in self.worlds)
        if k == 'any_fleet_in_orbit': return self.orbit == scope and self.test(v, 'fleet')
        if k == 'has_orbital_bombardment': return (self.bombing and self.orbit == scope) == (v == 'yes')
        if k == 'event_target:pshold_target': return self.target in self.worlds and self.test(v, self.target)
        if k == 'is_same_value': return scope == self.target if v.startswith('event_target:') else True
        if k == 'owner': return self.test(v, 'country')
        if k == 'is_country_type': return True
        raise AssertionError(('unmodeled predicate', k, v))

    def run(self, ident):
        event = EVENTS[ident]
        if self.test(get(event, 'trigger', [])):
            self.do(get(event, 'immediate', []))

    def do(self, block, scope='fleet'):
        self.scope_stack.append(scope)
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
                    assert ((self.orbit in self.worlds and self.bombing) or (self.orbit == 0 and self.test(TRIGGERS['pshold_wait_allowed']))) and not self.combat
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
                self.run('pshold.9')  # cleanup-triggered orbit callback must be inert
            elif k == 'remove_auto_move_target': pass
            elif k == 'queue_actions':
                assert not self.locked and not self.combat
                target = 0 if get(v, 'move_to') == 'event_target:pshold_sun' else self.target
                self.actions = [('move_to', target), ('orbit_planet', target)]
                self.orders = ['move_to_system_point_order']
            elif k == 'star': self.do(v, 0)
            elif k == 'set_variable':
                value = self.strength[scope] if get(v, 'value') == 'trigger:planet_garrison_strength' else next(x for (p, n), x in self.variables.items() if n == 'pshold_low')
                self.variables[(scope, get(v, 'which'))] = value
            elif k == 'clear_variable': self.variables.pop((scope, v), None)
            elif k == 'ordered_system_planet':
                targets = [p for p in self.worlds if self.test(get(v, 'limit', []), p)]
                assert get(v, 'order_by') == 'trigger:planet_garrison_strength' and get(v, 'inverse') == 'yes'
                if targets: self.do(v, min(targets, key=lambda p: (self.strength[p], p)))
            elif k in ('order_by', 'inverse', 'position'): pass
            elif k == 'solar_system': self.do(v, 'system')
            elif k == 'event_target:pshold_target': self.do(v, self.target)
            elif k in ('every_system_planet', 'random_system_planet'):
                for p in sorted(self.worlds):
                    if self.test(get(v, 'limit', []), p):
                        self.do(v, p)
                        if k == 'random_system_planet': break
            elif k == 'save_event_target_as':
                if v == 'pshold_target': self.target = scope
            elif k == 'set_timed_planet_flag': self.pins.add((scope, get(v, 'flag')))
            elif k == 'remove_planet_flag': self.pins.discard((scope, v))
            else: raise AssertionError(('unmodeled effect', k, v))
        self.scope_stack.pop()

    def tick(self):
        for flag in list(self.timed):
            self.timed[flag] -= 3
            if self.timed[flag] <= 0:
                self.flags.discard(flag)
                del self.timed[flag]
        self.run('pshold.2')

class Checks(unittest.TestCase):
    def approach(self):
        s = Sim();s.run('pshold.1');return s

    def bombard(self):
        s = self.approach();s.tick();s.orbit = s.target;s.bombing = True;s.run('pshold.9');return s

    def test_entry_never_locks_queued_movement(self):
        s = self.approach()
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')
        self.assertTrue(s.actions);self.assertEqual(s.scheduled, [('pshold.2', 3)])

    def test_orbit_without_bombardment_does_not_lock(self):
        s = self.approach();s.tick();s.orbit = s.target;s.run('pshold.9')
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'passive')
        s.bombing = True;s.tick();self.assertTrue(s.locked)

    def test_real_bombardment_retains_orders_even_when_lock_counts_as_disabled(self):
        s = self.bombard();n = s.clears
        for _ in range(50): s.tick()
        self.assertTrue(s.locked);self.assertEqual(s.clears, n);self.assertEqual(s.stance, 'passive')

    def test_legacy_stalled_lock_recovers_before_disabled_gate(self):
        s = Sim();s.flags = {'pshold_active', 'pshold_course', 'pshold_watch'}
        s.pins = {(1, 'pshold_pin@root')};s.locked = True;s.stance = 'passive'
        s.actions = [('orbit_planet', 1)];s.run('pshold.2')
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')
        self.assertEqual(s.actions[0], ('move_to', 1));self.assertIn('pshold_managed', s.flags)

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
        self.assertEqual(s.clears, n);self.assertIn('pshold_active', s.flags)
        s.combat = False;s.tick();self.assertNotIn('pshold_active', s.flags)
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')

    def test_colony_destroyed_or_friendly_retargets_without_approach_lock(self):
        s = self.bombard();s.worlds.remove(s.target);s.orbit = None;s.bombing = False;s.tick()
        self.assertEqual(s.target, 2);self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')

    def test_other_fleets_pins_survive_cleanup(self):
        s = self.bombard();s.pins.add((2, 'pshold_pin@other'));s.run('pshold.4')
        self.assertIn((2, 'pshold_pin@other'), s.pins);self.assertFalse(s.locked)

    def test_leave_orbit_unlocks_then_reapproaches(self):
        s = self.bombard();s.orbit = None;s.bombing = False;s.orders = [];s.run('pshold.9')
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive')
        s.tick();self.assertTrue(s.orders)

    def test_disabled_fleet_does_not_receive_movement(self):
        s = Sim();s.disabled = True;s.run('pshold.1')
        self.assertEqual(s.actions, []);self.assertFalse(s.locked)

    def test_release_mode_cleans_up(self):
        s = self.bombard();s.enabled = False;s.tick()
        self.assertFalse(s.locked);self.assertEqual(s.stance, 'aggressive');self.assertFalse(s.actions)

    def test_orbit_hooks_do_not_duplicate_watch_timer(self):
        s = self.bombard();n = len(s.scheduled)
        for _ in range(10):s.run('pshold.9')
        self.assertEqual(len(s.scheduled), n)

    def test_enemy_space_target_prevents_approach(self):
        s=Sim();s.space_targets=True;s.run('pshold.1')
        self.assertFalse(s.locked);self.assertFalse(s.actions);self.assertEqual(s.stance,'aggressive')
    def test_new_space_target_releases_bombardment(self):
        s=self.bombard();s.space_targets=True;s.tick()
        self.assertFalse(s.locked);self.assertFalse(s.actions);self.assertEqual(s.stance,'aggressive')
        s.space_targets=False;s.tick();self.assertTrue(s.actions);self.assertFalse(s.locked)

    def test_nearby_army_wait_approach_does_not_lock(self):
        s=Sim();s.near=True;s.strength={1:100,2:200};s.run('pshold.1')
        self.assertFalse(s.locked);self.assertEqual(s.actions[0],('move_to',0))
        s.tick();s.orbit=0;s.run('pshold.9')
        self.assertTrue(s.locked);self.assertIn('pshold_wait_lock',s.flags)
        n=s.clears
        for _ in range(20):s.tick()
        self.assertEqual(s.clears,n);self.assertTrue(s.locked)

    def test_wait_to_bombard_when_army_leaves_three_jumps(self):
        s=Sim();s.near=True;s.strength={1:100,2:200};s.run('pshold.1');s.tick();s.orbit=0;s.run('pshold.9')
        s.near=False;s.tick()
        self.assertFalse(s.locked);self.assertNotIn('pshold_wait_lock',s.flags)
        self.assertEqual(s.actions[0],('move_to',1))
        s.tick();s.orbit=1;s.bombing=True;s.run('pshold.9');self.assertTrue(s.locked)

    def test_bombard_to_wait_at_threshold(self):
        s=Sim();s.near=True;s.strength={1:201,2:100};s.run('pshold.1');s.tick();s.orbit=1;s.bombing=True;s.run('pshold.9')
        self.assertTrue(s.locked)
        s.strength[1]=200;s.tick()
        self.assertFalse(s.locked);self.assertNotIn('pshold_bombard_lock',s.flags)
        self.assertEqual(s.actions[0],('move_to',0))

    def test_minimum_above_threshold_and_retarget(self):
        s=Sim();s.near=True;s.strength={1:600,2:300};s.run('pshold.1')
        self.assertEqual(s.target,2)
        s.tick();s.orbit=2;s.bombing=True;s.run('pshold.9');self.assertTrue(s.locked)
        s.strength[2]=200;s.tick()
        self.assertEqual(s.target,1);self.assertFalse(s.locked);self.assertEqual(s.stance,'aggressive')

    def test_equal_strength_retains_current_target(self):
        s=Sim();s.near=True;s.strength={1:600,2:300};s.run('pshold.1')
        s.tick();s.orbit=2;s.bombing=True;s.run('pshold.9')
        s.strength[1]=300;s.tick();self.assertEqual(s.target,2);self.assertTrue(s.locked)

    def test_no_nearby_army_ignores_threshold_and_target_switch(self):
        s=self.bombard();s.strength={1:0,2:500};s.tick()
        self.assertEqual(s.target,1);self.assertTrue(s.locked)

    def test_wait_releases_for_space_combat_without_clearing_battle(self):
        s=Sim();s.near=True;s.strength={1:0,2:0};s.run('pshold.1');s.tick();s.orbit=0;s.run('pshold.9')
        s.combat=True;s.space_targets=True;s.orders=['combat'];n=s.clears;s.tick()
        self.assertFalse(s.locked);self.assertEqual(s.stance,'aggressive');self.assertEqual(s.clears,n)
        s.combat=False;s.tick();self.assertFalse(s.actions)

    def test_wait_lock_release_mode(self):
        s=Sim();s.near=True;s.strength={1:0,2:0};s.run('pshold.1');s.tick();s.orbit=0;s.run('pshold.9')
        s.enabled=False;s.tick();self.assertFalse(s.locked);self.assertFalse(s.actions)

if __name__ == '__main__': unittest.main()
