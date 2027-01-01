# GENUARY 2027 jan1 "No AI could do this."
# https://genuary.art/themes#jan1

class Player
  def initialize(people, row, seat)
    @people, @row, @seat = people, row, seat
    @volume = 0.45 + rand**2 * 1.3
    @length = 90 + rand * 300
    play
  end

  def play
    @start = frameCount + rand * 240
    @angle = PI + PI * (@seat + rand) / @people
    @reach = 130 * (@row + rand)
  end

  def fly(tone)
    time = (frameCount - @start) / @length
    return play if time > 1

    time.step(by: -0.02, to: 0).first(10).each_with_index do |past, i|
      fade = 0.42 * (1 - time)**1.5 * (1 - i / 10.0)
      next if fade < 0.04

      distance = @reach * (1 - (1 - past)**2)
      size = @volume * (85 + distance * (0.25 + 0.9 * time))
      drawingContext.globalAlpha = fade
      image(tone, cos(@angle) * distance, sin(@angle) * distance, size, size)
    end
  end
end

def setup
  createCanvas(700, 700)
  colorMode(HSB, 360, 100, 100, 100)
  imageMode(CENTER)

  @tone = createGraphics(200, 200)
  @tone.colorMode(HSB, 360, 100, 100, 100)
  @tone.noStroke
  @tone.fill(35, 78, 100, 2)
  100.times { |i| @tone.circle(100, 100, i**2 * 0.02) }

  @players = [7, 11, 9, 8, 7].flat_map.with_index(1) do |people, row|
    people.times.map { |seat| Player.new(people, row, seat) }
  end
end

def draw
  blendMode(BLEND)
  drawingContext.globalAlpha = 1
  background(8, 90, 6)

  blendMode(ADD)
  translate(width / 2, 540)
  @players.each { |player| player.fly(@tone) }
end