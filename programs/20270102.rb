# GENUARY 2027 jan2 "Y2K."
# https://genuary.art/themes#jan2

START = 1995
# フレーム数
ONE_YEAR = 140
RUSH = 640     # 駆け込み対応が終わって残り2台になる
MIDNIGHT = 820 # 99年だけほかの年より長い
CYCLE = 1200

# 直したがバグがあった2台
BUGGY = [{ wrong: "1900", delay: 90 }, { wrong: "19100", delay: 170 }]

class Machine
  attr_reader :wrong

  def initialize(x, y, w, h, short:, wrong: nil, delay: 0)
    @w, @h = w - 10, h - 10
    @x, @y = x + w / 2, y + h / 2
    @round = [@w, @h].min * 0.36
    @size = [@w * 0.27, @h * 0.34].min
    @wires = Array.new(7) { Array.new(4) { rand - 0.5 } }
    @short, @wrong, @delay = short, wrong, delay

    # 機械は同じまま、中の明かりだけが変わる
    hue = [17, 21, 25, 29, 33].sample
    @faces = {
      waiting: paint(215, 4, 78, alpha: 50),
      fixed: paint(hue, 88, 100, alpha: 84, glow: 1),
      arrived: paint(hue + 3, 98, 100, alpha: 89, glow: 1.4)
    }
    @faces[:broken] = paint(hue + 10, 95, 98, alpha: 50) if wrong
  end

  def plan(repair)
    @scenes = { waiting: 0, fixed: repair }
    @scenes[:broken] = MIDNIGHT if wrong
    @scenes[:arrived] = MIDNIGHT + @delay
  end

  def show(time)
    past = @scenes.select { |_, start| start <= time }
    before, now = [nil, *past.keys].last(2)
    change = before ? (time - past[now]).fdiv(12).clamp(0, 1) : 1
    worry = worry_at(time, now)

    push
    translate(@x + random(-worry, worry), @y)
    scale(1 + 0.1 * sin(change * PI))
    show_face(before, 1 - change) if change < 1
    show_face(now, change)
    show_year(time, now)
    pop
  end

  private

  def show_face(scene, alpha)
    drawingContext.globalAlpha = alpha
    image(@faces[scene], 0, 0)
    drawingContext.globalAlpha = 1
  end

  def show_year(time, now)
    year = year_at(time, now)
    fill(38, 55, 100)
    fill(4, 88, time % 30 < 18 ? 100 : 65) if now == :broken
    textSize(@size * [1, 4.3 / year.size].min)
    text(year, 0, @h * 0.08 + @size * 0.06)
  end

  def year_at(time, now)
    return wrong if now == :broken

    year = time < MIDNIGHT ? (START + time.div(ONE_YEAR)).clamp(..1999) : 2000
    @short || now == :waiting ? year.to_s[-2..] : year.to_s
  end

  def worry_at(time, now)
    return 2 if now == :broken
    return 0 unless now == :waiting && time > RUSH

    2 + 2.5 * (time - RUSH) / (MIDNIGHT - RUSH)
  end

  def paint(hue, saturation, brightness, alpha:, glow: 0)
    createGraphics(@w, @h).tap do |g|
      g.colorMode(HSB, 360, 100, 100, 100)
      g.rectMode(CENTER)
      g.translate(@w / 2, @h / 2)
      g.noStroke
      g.fill(hue, saturation, brightness, alpha)
      g.rect(0, 0, @w, @h, @round)

      # 中の明かり
      g.fill(hue + 12, 75, 100, 5 * glow)
      14.times { |i| g.rect(0, @h * 0.1, @w * (0.95 - i * 0.05), @h * (0.8 - i * 0.045), @round) }

      # 基板
      g.noFill
      g.stroke(hue, saturation, brightness * (glow > 0 ? 0.45 : 0.2), 65)
      g.strokeWeight(2)
      @wires.each do |wire|
        x, y, to_x, to_y = wire.zip([@w, @h, @w, @h]).map { |at, side| at * side * 0.74 }
        g.line(x, y, to_x, y)
        g.line(to_x, y, to_x, to_y)
        g.circle(x, y, 7)
        g.circle(to_x, to_y, 7)
      end

      # 年の表示枠
      g.noStroke
      g.fill(220, 20, 9, 90)
      g.rect(0, @h * 0.08, @size * 2.8, @size * 1.45, @size * 0.35)

      # ふちの厚み
      g.noFill
      14.times do |i|
        g.stroke(hue, saturation * 1.1, brightness * 0.72, 46 * (1 - i.fdiv(14))**2)
        g.rect(0, 0, @w - i * 2 - 1, @h - i * 2 - 1, @round - i)
      end

      # 表面のつや
      g.noStroke
      g.fill(40, 6, 100, 6)
      12.times { |i| g.rect(0, @h * (-0.36 - i * 0.004), @w * (0.8 - i * 0.02), @h * (0.19 - i * 0.012), @round) }
    end
  end
end

def split(x, y, w, h)
  return [[x, y, w, h]] if [w, h].max < 200

  cut = rand(0.4..0.6)
  if w > h
    split(x, y, w * cut, h) + split(x + w * cut, y, w * (1 - cut), h)
  else
    split(x, y, w, h * cut) + split(x, y + h * cut, w, h * (1 - cut))
  end
end

# はじめはまばらに、99年にかけて一気に対応が進み、最後に2台が取り残される
def schedule
  last = @machines.reject(&:wrong).sample(2)
  rest = (@machines - last).shuffle
  rest.each_with_index do |machine, i|
    machine.plan(60 + (RUSH - 72) * i.fdiv(rest.size - 1)**0.5)
  end
  last.zip([730, 800]) { |machine, repair| machine.plan(repair) }
end

def setup
  createCanvas(700, 700)
  colorMode(HSB, 360, 100, 100, 100)
  imageMode(CENTER)
  textAlign(CENTER, CENTER)
  textFont("monospace")
  textStyle(BOLD)
  noStroke
  @machines = split(8, 8, 684, 684).shuffle.map.with_index do |place, i|
    Machine.new(*place, short: i % 3 == 2, **BUGGY.fetch(i, {}))
  end
  schedule
end

def draw
  time = frameCount % CYCLE
  schedule if time.zero?
  dawn = (time - MIDNIGHT).fdiv(30).clamp(0, 1)
  background(220, 12, 13)
  background(210, 3, 100, 100 * dawn)
  @machines.each { |machine| machine.show(time) }
end