class Battle
  MAX_HP = 1000

  attr_reader :hero, :hero_hp, :monster_hp

  def initialize
    @hero = Hero.new
    @hero_hp = Hero::MAX_HP
    @monster_hp = MAX_HP
  end

  def attack
    return if @monster_hp.zero? || @hero_hp.zero?

    power = @hero.attack_power
    @monster_hp = [@monster_hp - power, 0].max
    @hero_hp -= 40 if @monster_hp.positive?
    power
  end
end
