require "minitest/autorun"
require_relative "../lib/game_state"

abort "Run the tests with RUBY_BOX=1" unless Ruby::Box.enabled?

class GameTest < Minitest::Test
  def setup
    @state = GameState.new
    @manager = @state.manager
  end

  def test_shared_mode_patches_the_same_class_on_existing_heroes
    heroes = @manager.worlds.map(&:hero)
    assert_equal 1, heroes.map(&:class).uniq.size
    assert_equal [100, 100, 100], @manager.powers

    @state.patch(:power, 0.5)
    assert_equal [200, 200, 200], heroes.map(&:attack_power)
    assert_equal [true, true, true], 3.times.map { |i| @state.patch_changed?(i) }
    @state.patch(:cheat, 1.0)
    assert_equal [9999, 9999, 9999], heroes.map(&:attack_power)
    assert_match(/問題/, @state.message)
    @state.attack([0, 1, 2], 2.0)
    assert_equal [0, 0, 0], @manager.worlds.map(&:monster_hp)
    assert_equal [9999, 9999, 9999], @state.motions.map(&:damage)
  end

  def test_boxed_mode_loads_distinct_classes_and_patches_each_target
    @state.toggle
    heroes = @manager.worlds.map(&:hero)
    assert_equal 3, heroes.map(&:class).uniq.size
    assert_equal [100, 100, 100], @manager.powers
    original = heroes.map { |hero| hero.method(:attack_power).source_location }

    @state.patch(:power, 0.5)
    assert_equal [100, 200, 100], heroes.map(&:attack_power)
    assert_equal [false, true, false], 3.times.map { |i| @state.patch_changed?(i) }
    @state.patch(:cheat, 1.0)
    assert_equal [false, false, true], 3.times.map { |i| @state.patch_changed?(i) }
    sources = heroes.map { |hero| hero.method(:attack_power).source_location }
    assert_equal original.first, sources[0]
    assert_equal WorldManager::POWER_PATCH, sources[1].first
    assert_equal WorldManager::CHEAT_PATCH, sources[2].first
    assert_equal [100, 200, 9999], heroes.map(&:attack_power)
    assert_match(/成功/, @state.message)

    @state.attack([0, 1, 2], 2.0)
    assert_equal [900, 800, 0], @manager.worlds.map(&:monster_hp)
    assert_equal [960, 960, 1000], @manager.worlds.map(&:hero_hp)
    assert_equal [100, 200, 9999], @state.motions.map(&:damage)
  end

  def test_second_patch_can_be_power
    @state.patch(:cheat, 1.0)
    @state.patch(:power, 2.0)
    assert_equal [200, 200, 200], @manager.powers

    @state.toggle
    @state.patch(:cheat, 3.0)
    @state.patch(:power, 4.0)
    assert_equal [100, 200, 9999], @manager.powers
  end

  def test_reset_and_toggle_rebuild_the_classes_and_health
    2.times do
      previous_classes = @manager.worlds.map { |world| world.hero.class }
      @state.patch(:cheat, 1.0)
      @state.attack([0, 1, 2], 2.0)
      @state.reset
      assert_empty previous_classes & @manager.worlds.map { |world| world.hero.class }
      assert_equal [100, 100, 100], @manager.powers
      assert_equal [1000, 1000, 1000], @manager.worlds.map(&:monster_hp)
      assert_equal [1000.0, 1000.0, 1000.0], @state.motions.map(&:monster_hp)
      assert_nil @state.patch_kind

      @state.patch(:power, 3.0)
      @state.toggle
      assert_equal [100, 100, 100], @manager.powers
      assert_equal [1000, 1000, 1000], @manager.worlds.map(&:monster_hp)
    end
  end

  def test_single_world_attack_hud_eases_to_actual_hp
    @state.select(1)
    @state.attack([@state.selected], 1.0)
    @state.attack([@state.selected], 1.1)
    assert_equal [1000, 900, 1000], @manager.worlds.map(&:monster_hp)
    assert_equal [1000, 960, 1000], @manager.worlds.map(&:hero_hp)
    assert_equal 1000.0, @state.motions[1].monster_hp
    @state.update(0.02)
    assert_operator @state.motions[1].monster_hp, :<, 1000
    assert_operator @state.motions[1].monster_hp, :>, 900
    60.times { @state.update(1.0 / 60) }
    assert_equal 900.0, @state.motions[1].monster_hp
    assert_equal 960.0, @state.motions[1].hero_hp
  end

  def test_defeated_enemy_cannot_be_attacked_again
    @state.patch(:cheat, 1.0)
    @state.attack([0], 2.0)
    @state.attack([0], 4.0)
    assert_equal 0, @manager.worlds[0].monster_hp
    assert_equal 1000, @manager.worlds[0].hero_hp
    assert_in_delta 2.0, @state.motions[0].age(4.0)
  end
end
