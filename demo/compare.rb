abort "Run: RUBY_BOX=1 ruby demo/compare.rb" unless defined?(Ruby::Box) && Ruby::Box.enabled?

require_relative "../lib/world_manager"

manager = WorldManager.new
2.times do
  puts(manager.boxed? ? "\nWith Ruby Box" : "Without Ruby Box")
  puts "Hero: #{3.times.map { |index| manager.class_label(index) }.join(' | ')}"
  puts "Before patch: ATK #{manager.powers.join(' / ')}"
  manager.apply_patch(:power)
  puts "Power patch:  ATK #{manager.powers.join(' / ')}"
  manager.apply_patch(:cheat)
  puts "Cheat patch:  ATK #{manager.powers.join(' / ')}"
  manager.worlds.each(&:attack)
  puts "Attack All:   Enemy HP #{manager.worlds.map(&:monster_hp).join(' / ')}"
  manager.toggle
end
