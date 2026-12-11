require_relative "dungeon_atlas"

class BattleRenderer
  THEMES = [
    { ink: 0xffa3d3ff, edge: 0xff426b95, panel: 0xff142439, tile: 0xffa1b9e3, banner: "blue", enemy: "goblin_idle_anim", scale: 5, label: "GOBLIN" },
    { ink: 0xffa9ebc0, edge: 0xff47785e, panel: 0xff152b26, tile: 0xffa0c4af, banner: "green", enemy: "masked_orc_idle_anim", scale: 5, label: "ORC" },
    { ink: 0xfff1b4df, edge: 0xff8d4b7c, panel: 0xff301c35, tile: 0xffc3a1c9, banner: "red", enemy: "chort_idle_anim", scale: 5, label: "DEMON" }
  ].freeze

  def initialize(ui)
    @ui = ui
    @atlas = DungeonAtlas.new
    @hero = @atlas.frames("knight_m_idle_anim", 4)
    @run = @atlas.frames("knight_m_run_anim", 4)
    @sword = @atlas["weapon_regular_sword"]
    @flames = @atlas.frames("wall_fountain_mid_red_anim", 3)
    @enemies = THEMES.map { |theme| @atlas.frames(theme[:enemy], 4) }
    @rooms = THEMES.map { |theme| Gosu.record(384, 240) { room(theme) } }
  end

  def draw(state, index, x, time)
    theme = THEMES.fetch(index)
    battle = state.manager.worlds.fetch(index)
    motion = state.motions.fetch(index)
    ink = theme[:ink]
    selected = state.selected == index

    @ui.rect(x, 116, 396, 412, selected ? ink : theme[:edge])
    @ui.rect(x + 2, 118, 392, 408, theme[:panel])
    @ui.rect(x + 2, 118, 392, 3, theme[:edge])
    @ui.rect(x + 16, 135, 28, 28, theme[:edge])
    @ui.label(index + 1, x + 30, 139, 19, align: 0.5, face: :mono)
    @ui.label(WorldManager::NAMES[index], x + 54, 131, 29, face: :title)
    @ui.label(state.manager.class_label(index), x + 17, 172, 16, color: ink, face: :mono)
    @ui.label("ATK", x + 378, 176, 14, color: ink, align: 1, face: :mono)
    power = battle.hero.attack_power
    power_color = case power
    when 200 then 0xffabe8c4
    when 9999 then 0xffffca85
    else 0xfff9f1e6
    end
    @ui.label(power, x + 378, 138, 34, color: power_color, align: 1, face: :mono)

    stage(state, battle, motion, index, x + 6, time, theme)
    hp(x + 17, "HERO", battle.hero_hp, motion.hero_hp, ink)
    hp(x + 204, theme[:label], battle.monster_hp, motion.monster_hp, 0xfff3a086)
  end

  private

  def room(theme)
    tint = theme[:tile]
    5.times do |row|
      8.times do |col|
        tile = case row
        when 0 then "wall_top_mid"
        when 1 then "wall_mid"
        else "floor_#{1 + (row * 7 + col * 11) % 8}"
        end
        @atlas[tile].draw(col * 48, row * 48, 0, 3, 3, tint)
      end
    end
    [1, 6].each do |col|
      @atlas["wall_banner_#{theme[:banner]}"].draw(col * 48, 48, 1, 3, 3)
    end
    @atlas["column"].draw(0, 39, 1, 3, 3, tint)
    @atlas["column"].draw(336, 39, 1, 3, 3, tint)
    @atlas["crate"].draw(21, 160, 1, 2, 2, tint)
    @atlas["skull"].draw(338, 198, 1, 2, 2, tint)
  end

  def stage(state, battle, motion, index, x, time, theme)
    @ui.rect(x, 201, 384, 240, 0xff17131b)
    @rooms[index].draw(x, 201, 2)
    @ui.rect(x, 201, 384, 46, 0x3b100c16, 3)
    @ui.rect(x, 427, 384, 14, 0x4b100c16, 3)
    [2, 5].each do |col|
      flame = @flames[(time * 8 + col).to_i % @flames.length]
      flame.draw(x + col * 48, 249, 3, 3, 3)
    end

    age = motion.age(time)
    striking = age < 0.42
    lunge = striking ? Math.sin(Math::PI * age / 0.42) * 114 : 0
    hero_x = (x + 103 + lunge).round
    monster_x = (x + 274 + (age < 0.46 ? 23 * (1 - age / 0.46) : 0)).round
    idle_frame = (time * 6).to_i % 4
    down = battle.monster_hp.zero?
    @ui.shadow(hero_x, 413, 64, 4)
    @ui.shadow(monster_x, 413, 70, 4) if !down || age < 0.55

    hero = striking ? @run[(age * 20).to_i % 4] : @hero[idle_frame]
    hero.draw_rot(hero_x, 415, 5, 0, 0.5, 1, 5, 5)
    if striking
      angle = -110 + age / 0.42 * 225
      @sword.draw_rot(hero_x + 21, 380, 6, angle, 0.5, 0.88, 4, 4)
    else
      @sword.draw_rot(hero_x + 28, 382, 6, 36, 0.5, 0.88, 3, 3)
    end

    if down && age >= 0.55
      @ui.label("DEFEATED", x + 275, 361, 18, align: 0.5, color: theme[:ink], face: :mono, z: 7)
    else
      draw_monster(index, theme, idle_frame, monster_x, age, down)
    end
    sparks(x + 274, age, motion.damage) if age < 1.65
    if state.patch_changed?(index)
      patch_effect(x, time - state.patched_at, state.patch_kind)
    end
  end

  def draw_monster(index, theme, frame, x, age, down)
    height = theme[:scale]
    flash = age < 0.28 && (age * 25).to_i.even?
    alpha = down ? ((1 - age / 0.55) * 255).clamp(0, 255).to_i : 255
    shade = (alpha << 24) | (flash ? 0xff8888 : 0xffffff)
    angle = down ? age * 110 : 0
    @enemies[index][frame].draw_rot(x, 415, 5, angle, 0.5, 1, -height, height, shade)
  end

  def sparks(x, age, damage)
    cheat = damage == 9999
    rgb = cheat ? 0xff9ccb : 0xffefb6
    if age < 0.42
      8.times do |i|
        angle = i * Math::PI / 4
        distance = 10 + age * 135
        @ui.rect(x + Math.cos(angle) * distance, 365 + Math.sin(angle) * distance,
                 4, 4, 0xff000000 | rgb, 7)
      end
    end
    alpha = [((1.65 - age) * 560).to_i, 255].min
    @ui.label("−#{damage}", x, 347 - age * 48, cheat ? 33 : 26,
              align: 0.5, color: (alpha << 24) | rgb, face: :mono, z: 8)
  end

  def patch_effect(x, age, kind)
    return if age >= 0.9

    alpha = ((1 - age / 0.9) * 110).to_i
    fill, line = kind == :power ? [0x389568, 0xb7ffda] : [0xca387f, 0xffb7e2]
    @ui.rect(x, 201, 384, 240, (alpha << 24) | fill, 8)
    @ui.rect(x, 206 + age * 245, 384, 3, (alpha << 24) | line, 9)
  end

  def hp(x, name, actual, displayed, ink)
    @ui.label(name, x, 463, 15, color: ink, face: :mono)
    @ui.label(actual.to_s, x + 174, 453, 27, align: 1, face: :mono)
    @ui.rect(x, 490, 174, 11, 0xff090b12)
    @ui.rect(x + 1, 491, (172 * displayed / 1000).round, 9, ink) if displayed.positive?
    @ui.rect(x, 505, 174, 1, 0x227e879a)
  end
end
