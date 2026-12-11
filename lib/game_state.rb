require_relative "world_manager"

class GameState
  class Motion
    attr_reader :damage, :monster_hp, :hero_hp

    def initialize(battle)
      @monster_hp = battle.monster_hp.to_f
      @hero_hp = battle.hero_hp.to_f
    end

    def hit(damage, time)
      @damage = damage
      @hit_at = time
    end

    def age(time)
      @hit_at ? time - @hit_at : Float::INFINITY
    end

    def update(battle, elapsed)
      weight = [elapsed * 7, 1].min
      @monster_hp = approach(@monster_hp, battle.monster_hp, weight)
      @hero_hp = approach(@hero_hp, battle.hero_hp, weight)
    end

    private

    def approach(current, target, weight)
      current += (target - current) * weight
      (current - target).abs < 0.5 ? target.to_f : current
    end
  end

  PATCH_NAMES = { power: "パワー", cheat: "チート" }.freeze

  attr_reader :manager, :motions, :message, :log, :patch_kind, :patched_at, :selected

  def initialize
    @manager = WorldManager.new
    clear
  end

  def reset
    @manager.reset
    clear
  end

  def toggle
    @manager.toggle
    clear
  end

  def select(index)
    @selected = index
  end

  def patch(kind, time)
    name = PATCH_NAMES.fetch(kind)
    previous = @manager.powers
    @manager.apply_patch(kind)
    current = @manager.powers
    @patch_targets = current.each_index.select { |index| current[index] != previous[index] }
    @patch_kind = kind
    @patched_at = time
    @message = if @manager.boxed?
      "成功：#{name}世界だけにパッチを適用"
    else
      "問題：#{name}パッチがすべての世界に適用された！"
    end
    @log = "Hero#attack_power  /  ATK  #{current.join('  ·  ')}"
  end

  def patch_changed?(index) = @patch_targets.include?(index)

  def attack(indices, time)
    attacks = indices.filter_map do |index|
      motion = @motions.fetch(index)
      next if motion.age(time) < 0.52

      battle = @manager.worlds.fetch(index)
      damage = battle.attack
      next unless damage

      motion.hit(damage, time)
      "#{WorldManager::NAMES.fetch(index).split.first} −#{damage}"
    end
    unless attacks.empty?
      remaining = @manager.worlds.map(&:monster_hp).join("  ·  ")
      @log = "#{attacks.join('  /  ')}     |     Enemy HP  #{remaining}"
    end
  end

  def update(elapsed)
    @motions.zip(@manager.worlds).each { |motion, battle| motion.update(battle, elapsed) }
  end

  private

  def clear
    @motions = @manager.worlds.map { |battle| Motion.new(battle) }
    @patch_kind = nil
    @patch_targets = []
    @patched_at = nil
    @selected = 0
    @message = "パッチを当てると、どの世界が変わる？"
    @log = "Hero#attack_power  /  ATK  #{@manager.powers.join('  ·  ')}"
  end
end
