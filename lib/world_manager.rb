class WorldManager
  WORLD_CODE = File.expand_path("world", __dir__)
  HERO = File.join(WORLD_CODE, "hero.rb")
  BATTLE = File.join(WORLD_CODE, "battle.rb")
  POWER_PATCH = File.join(WORLD_CODE, "power_patch.rb")
  CHEAT_PATCH = File.join(WORLD_CODE, "cheat_patch.rb")
  PATCHES = { power: [1, POWER_PATCH].freeze, cheat: [2, CHEAT_PATCH].freeze }.freeze
  NAMES = ["Normal World", "Power World", "Cheat World"].freeze

  attr_reader :worlds, :mode

  def initialize(mode = :shared)
    @mode = mode
    reset
  end

  def boxed? = @mode == :boxed

  def reset
    if boxed?
      raise "Start Ruby with RUBY_BOX=1" unless Ruby::Box.enabled?

      @shared = nil
      @boxes = Array.new(3) do
        box = Ruby::Box.new
        box.load(HERO)
        box.load(BATTLE)
        box
      end
      @worlds = @boxes.map { |box| box::Battle.new }
    else
      @boxes = nil
      # A fresh namespace shares one ordinary Hero class across the three worlds.
      @shared = Module.new
      load HERO, @shared
      load BATTLE, @shared
      @worlds = Array.new(3) { @shared::Battle.new }
    end
  end

  def toggle
    @mode = boxed? ? :shared : :boxed
    reset
  end

  def apply_patch(kind)
    index, path = PATCHES.fetch(kind)
    if boxed?
      @boxes.fetch(index).load(path)
    else
      load path, @shared
    end
  end

  def powers
    @worlds.map { |battle| battle.hero.attack_power }
  end

  def class_label(index)
    prefix = boxed? ? "Box #{index + 1} / Hero" : "Shared / Hero"
    "#{prefix} ##{@worlds.fetch(index).hero.class.object_id.to_s(16).upcase}"
  end
end
