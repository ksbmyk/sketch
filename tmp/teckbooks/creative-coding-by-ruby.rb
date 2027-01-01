# 「Rubyではじめるクリエイティブコーディング」表紙（中綴じ・見開き）
# 仕上がり296x210mm＋塗り足し5mm、350dpi
# 白インクが乗るところを黒で描いています

DPI = 350
MM = DPI / 25.4 # 1mmあたりのピクセル数

def mm(value)
  (value * MM).round
end

DIAMETER = mm(40) # 七宝の円の直径
WEIGHT = mm(1.5)  # 線の太さ
FONT = "Hiragino Sans"
CENTER_X = mm(227)      # 表1の横の中心
BACK_CENTER_X = mm(79)  # 表4の横の中心

def setup
  createCanvas(mm(306), mm(220))
  noLoop
end

def draw
  background(255) # インクが乗らないところ（紙の青）
  draw_shippo
  draw_title
  draw_circle_name
end

def draw_shippo
  stroke(0) # インクが乗るところ（白インク）
  noFill
  strokeWeight(WEIGHT)

  (0..height).step(DIAMETER) do |y|
    (0..width).step(DIAMETER) do |x|
      ellipse(x, y - DIAMETER / 2, DIAMETER)
      ellipse(x + DIAMETER / 2, y, DIAMETER)
    end
  end
end

def draw_title
  # タイトル用に柄を抜く（柄の格子1マスぶん）
  noStroke
  fill(255)
  rect(mm(167), mm(80), mm(120), mm(40))

  fill(0)
  textAlign(CENTER, CENTER)
  textFont(FONT)
  textSize(mm(8))
  text("Rubyではじめる", CENTER_X, mm(94))
  text("クリエイティブコーディング", CENTER_X, mm(107))
end

def draw_circle_name
  # サークル名用に柄を抜く
  noStroke
  fill(255)
  rect(mm(44), mm(177), mm(70), mm(16))

  fill(0)
  textAlign(CENTER, CENTER)
  textFont(FONT)
  textSize(mm(5))
  text("chobishiba lab", BACK_CENTER_X, mm(185))
end
