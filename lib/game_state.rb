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

  attr_reader :manager, :motions, :message, :log, :patched, :patched_at, :selected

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

  def patch(time)
    return if @patched

    @manager.apply_patch
    @patched = true
    @patched_at = time
    @message = if @manager.boxed?
      "成功：チート世界だけが変化した！"
    else
      "問題：すべての世界にチートが適用されてしまった！"
    end
    @log = "Hero#attack_power  /  ATK  #{@manager.powers.join('  ·  ')}"
  end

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
    @patched = false
    @patched_at = nil
    @selected = 0
    @message = "チートパッチを当てると、どの世界が変わる？"
    @log = "Hero#attack_power  /  ATK  #{@manager.powers.join('  ·  ')}"
  end
end
