import processing.serial.*; // シリアル通信のライブラリ
PGraphics pg;

Serial myPort; // シリアルポートオブジェクト

// パラメータ（Arduinoからの入力で更新）
int circleCount = 10;    // 円の個数
float circleSize = 100;  // 円のサイズ
float hueValue = 100;    // 色相
float distance = 50;     // 距離
float alphaValue = 50;  // 透明度
float speed = 0.05;      // アニメーションの速度

float angleOffset = 0;   // 円を動かす調整値
boolean isDarkMode = false; // トグルスイッチの状態

int baseSize = 600;
float scaleFactor;

void setup() {
  //fullScreen(); // 全画面に表示
  size(600, 600);
  pg = createGraphics(3500, 3500);

  //println(Serial.list()); // 利用可能なポートを確認（デバッグ用）
  //myPort = new Serial(this, Serial.list()[1], 9600); // 1 : /dev/cu.usbmodem101 を使う
  //myPort.bufferUntil('\n'); // 改行までのデータを待機
  
  scaleFactor = (float) 3500 / 600;
noLoop();
}

float distanceOffset = 0;

void draw() {
  pg.beginDraw();
  pg.colorMode(HSB, 360, 100, 100, 255); // 色の指定をHBSモードに
  pg.noStroke();  // 円の枠は表示しない

  if (isDarkMode) {
    // ON のとき
    pg.background(0, 0, 0); // 背景を黒くする
    pg.blendMode(ADD); // 明るくなる色の混ぜ方モード
  } else {
    // OFF のとき
    pg.background(0, 0, 100); // 背景を白くする
    pg.blendMode(MULTIPLY); // 暗くなる色の混ぜ方モード
  }

  angleOffset += speed; // 速さを追加する
  pg.translate(pg.width / 2, pg.height / 2); // 中心を画面の真ん中にする（デフォルトは左上）
  pg.scale(scaleFactor); // **ここで拡大**
  pg.fill(hueValue, 80, 100, alphaValue); // 色を指定（色相, 彩度, 明度, 透明度）

  for (int i = 0; i < circleCount; i++) { // circleCountの数だけ繰り返す
    float angle = TWO_PI / circleCount * i + angleOffset; // 円周上に並べるために角度を計算
    float x = cos(angle) * distance;  // 中心から distance 分離れたX座標を計算
    float y = sin(angle) * distance;  // 中心から distance 分離れたX座標を計算

    pg.circle(x, y, circleSize + (i % 2 == 0 ? 30 : -30)); // x, yの場所に円を描く大きさは偶数回目は+30、奇数回目は-30する
  }
  
  pg.endDraw();
  image(pg, 0, 0, baseSize, baseSize);
}


void keyPressed() {
  if (key == 's') {
    String timestamp = year() + nf(month(), 2) + nf(day(), 2) + "_" + nf(hour(), 2) + nf(minute(), 2) + nf(second(), 2);
    String filename = "output_" + timestamp + ".png";

    // 高解像度の画像を保存
    pg.save(filename);
    println("High-resolution image saved!");
  }
}

void serialEvent(Serial myPort) {
  // シリアルポートに利用可能なデータがあるかチェック
  int availableData = myPort.available();
  println("Available data: " + availableData); // バッファ内のデータ量を表示

  if (availableData > 0) {
    // シリアルポートからデータを読み取る
    String data = myPort.readStringUntil('\n');
    if (data != null) {
      data = trim(data); // 前後の空白を削除
      println("Received Data: " + data); // 受け取ったデータを表示
     
      String[] values = split(data, ','); // カンマで分割

      if (values.length == 2) { // [n, xx]の形のときのみ処理
        switch (values[0]) {
          case "T":
            isDarkMode = values[1].equals("1");
            break;
          case "0":
            circleCount = int(map(int(values[1]), 0, 1023, 1, 100));
            //println("circleCount: " + circleCount);
            break;
          case "1":
            circleSize = map(int(values[1]), 0, 1023, 31, 500);
            //println("circleSize: " + circleSize);
            break;
          case "2":
            hueValue = map(int(values[1]), 0, 1023, 0, 360);
            //println("hueValue: " + hueValue);
            break;
          case "3":
            distance = map(int(values[1]), 0, 1023, 0, 500);
            //println("distance: " + distance);
            break;
          case "4":
            alphaValue = map(int(values[1]), 0, 1023, 50, 255);
            //println("alphaValue: " + alphaValue);
            break;
          case "5":
            speed = map(int(values[1]),0 , 1023, 0.01, 0.5);
            //println("speed: " + speed);
            break;
          default:
            println("Error");
            break;
        }
      }
    }
  }
}
