require_relative "game_state"
require_relative "battle_renderer"

class GameWindow < Gosu::Window
  WIDTH = 1280
  HEIGHT = 720
  BUTTONS = [
    [28, 145, "1–3", "Attack", :attack_selected],
    [183, 195, "SPACE", "Attack All", :attack_all],
    [388, 239, "W", "Apply Power Patch", :power_patch],
    [637, 240, "P", "Apply Cheat Patch", :cheat_patch],
    [887, 132, "R", "Reset", :reset],
    [1029, 223, "B", "Switch Mode", :toggle]
  ].map(&:freeze).freeze
  MODE_BUTTONS = [[879, 178, "Without Ruby Box"], [1063, 189, "With Ruby Box"]].freeze

  def initialize
    super(WIDTH, HEIGHT)
    self.caption = "Ruby Box RPG"
    @state = GameState.new
    @fonts = {}
    @battles = BattleRenderer.new(self)
    @last_update = seconds
  end

  def update
    now = seconds
    @state.update(now - @last_update)
    @last_update = now
  end

  def draw
    time = seconds
    rect(0, 0, WIDTH, HEIGHT, 0xff0d101a, 0)
    rect(0, 0, WIDTH, 5, 0xffc95579, 1)
    header
    3.times { |index| @battles.draw(@state, index, 28 + index * 414, time) }
    controls
    status
  end

  def button_down(id)
    case id
    when Gosu::KB_1, Gosu::KB_2, Gosu::KB_3
      attack_world([Gosu::KB_1, Gosu::KB_2, Gosu::KB_3].index(id))
    when Gosu::KB_SPACE then attack_all
    when Gosu::KB_W then power_patch
    when Gosu::KB_P then cheat_patch
    when Gosu::KB_R then reset
    when Gosu::KB_B then toggle
    when Gosu::KB_ESCAPE then close
    when Gosu::MS_LEFT then click
    end
  end

  def needs_cursor? = true

  def rect(x, y, width, height, color, z = 1)
    Gosu.draw_rect(x, y, width, height, color, z)
  end

  def label(text, x, y, size, color: 0xfff8eee5, align: 0, face: :body, z: 10)
    font_for(size, face).draw_text_rel(text.to_s, x, y, z, align, 0, 1, 1, color)
  end

  def shadow(x, y, width, z)
    rect(x - width / 2 + 5, y, width - 10, 8, 0x9c0b0910, z)
    rect(x - width / 2, y + 2, width, 4, 0x700b0910, z)
  end

  private

  def font_for(size, face)
    @fonts[[size, face]] ||= begin
      name, bold = case face
      when :title then ["Georgia", true]
      when :mono then ["Menlo", true]
      else ["Hiragino Sans", false]
      end
      Gosu::Font.new(size, name: name, bold: bold)
    end
  end

  def seconds = Gosu.milliseconds / 1000.0

  def header
    draw_gem
    label("RUBY BOX RPG", 89, 20, 53, face: :title)
    label("Ruby 4.0 の新機能 × 2D ゲーム", 93, 78, 17, color: 0xffdbb9c9)
    label("現在のモード", 879, 22, 16, color: 0xffd9c3d2)
    label("RUBY_BOX=#{Ruby::Box.enabled? ? '1' : '0'}  /  VM ACTIVE", 1252, 23, 14,
          color: 0xff9de2bc, align: 1, face: :mono)
    MODE_BUTTONS.each_with_index do |(x, width, title), index|
      active = @state.manager.boxed? == (index == 1)
      rect(x, 50, width, 43, active ? 0xffd78ea7 : 0xff454053)
      rect(x + 1, 51, width - 2, 41, active ? 0xff62334c : 0xff1b1a27)
      label(title, x + width / 2, 61, 18, align: 0.5, face: :title)
    end
  end

  def draw_gem
    Gosu.draw_triangle(29, 47, 0xfff7b2c4, 44, 31, 0xfff7b2c4, 57, 47, 0xffec819f, 2)
    Gosu.draw_triangle(44, 31, 0xffed8eab, 68, 31, 0xffed8eab, 57, 47, 0xffd95d81, 2)
    Gosu.draw_triangle(68, 31, 0xfff3a7ba, 82, 47, 0xffb44a72, 57, 47, 0xffd36086, 2)
    Gosu.draw_triangle(29, 47, 0xffd55581, 57, 47, 0xffb73361, 57, 77, 0xff802744, 2)
    Gosu.draw_triangle(57, 47, 0xffec7595, 82, 47, 0xff9b375e, 57, 77, 0xff74213f, 2)
  end

  def controls
    title_font = font_for(20, :title)
    key_font = font_for(15, :mono)
    BUTTONS.each do |x, width, key, title, action|
      hot = hit?(x, 549, width, 49)
      edge, fill, hover = case action
      when :power_patch then [0xff79ae93, 0xff234e41, 0xff32644f]
      when :cheat_patch then [0xffd785a5, 0xff60304b, 0xff803b60]
      else [0xff4e5167, 0xff252639, 0xff383b53]
      end
      rect(x, 549, width, 49, edge)
      rect(x + 1, 550, width - 2, 47, hot ? hover : fill)
      key_width = key_font.text_width(key).ceil + 16
      title_width = title_font.text_width(title)
      gap = 10
      available_width = width - 20 - gap - key_width
      scale = [available_width / title_width, 1.0].min
      group_width = key_width + gap + title_width * scale
      group_x = x + (width - group_width) / 2.0
      title_y = 549 + (49 - title_font.height * scale) / 2.0

      rect(group_x, 560, key_width, 27, 0xff141421)
      label(key, group_x + key_width / 2.0, 565, 15, align: 0.5, color: 0xffeec7d9, face: :mono)
      title_font.draw_text(title, group_x + key_width + gap, title_y, 10, scale, scale, 0xfff8eee5)
    end
  end

  def status
    rect(28, 618, 1224, 74, 0xff393041)
    rect(29, 619, 1222, 72, 0xff191621)
    tone = if !@state.patch_kind
      0xffdbcddd
    elsif @state.manager.boxed?
      0xffabe8c4
    else
      0xffffa9c1
    end
    rect(29, 619, 4, 72, tone)
    label(@state.message, 47, 626, 27, color: tone)
    label(@state.log, 48, 662, 16, face: :mono, color: 0xffd0bdd1)
    label("ESC  Quit", 1234, 663, 14, align: 1, face: :mono, color: 0xffc1acc5)
  end

  def hit?(x, y, w, h)
    mouse_x >= x && mouse_x < x + w && mouse_y >= y && mouse_y < y + h
  end

  def click
    MODE_BUTTONS.each_with_index do |(x, width, _title), index|
      return select_mode(index) if hit?(x, 50, width, 43)
    end
    BUTTONS.each do |x, width, _key, _title, action|
      return send(action) if hit?(x, 549, width, 49)
    end
    3.times do |index|
      return @state.select(index) if hit?(28 + index * 414, 116, 396, 412)
    end
  end

  def select_mode(index)
    toggle if @state.manager.boxed? != (index == 1)
  end

  def attack_world(index)
    @state.select(index)
    @state.attack([index], seconds)
  end

  def attack_selected = attack_world(@state.selected)
  def attack_all = @state.attack([0, 1, 2], seconds)
  def power_patch = @state.patch(:power, seconds)
  def cheat_patch = @state.patch(:cheat, seconds)
  def reset = @state.reset
  def toggle = @state.toggle
end
