abort "Ruby 4.0 and RUBY_BOX=1 are required. Run: RUBY_BOX=1 bundle exec ruby main.rb" unless
  defined?(Ruby::Box) && Ruby::Box.enabled?

require "gosu"
require_relative "lib/game_window"

GameWindow.new.show
