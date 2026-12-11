class DungeonAtlas
  PATH = File.expand_path("../assets/dungeon", __dir__)

  def initialize
    @path = File.join(PATH, "0x72_DungeonTilesetII_v1.7.png")
    @rectangles = File.readlines(File.join(PATH, "tile_list_v1.7.txt")).to_h do |line|
      name, *coordinates = line.split
      [name, coordinates.map(&:to_i)]
    end
    @images = {}
  end

  def [](name)
    @images[name] ||= Gosu::Image.new(@path, rect: @rectangles.fetch(name), retro: true)
  end

  def frames(prefix, count)
    Array.new(count) { |frame| self["#{prefix}_f#{frame}"] }
  end
end
