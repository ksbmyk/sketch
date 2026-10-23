import processing.serial.*; // シリアル通信のライブラリ

Serial myPort; // シリアルポートオブジェクト

// パラメータ（Arduinoからの入力で更新）
int circleCount = 10;    // 円の個数
float circleSize = 150;  // 円のサイズ
float hueValue = 200;    // 色相
float alphaValue = 150;  // 透明度
float distance = 200;     // 距離

float speed = 0.05;      // アニメーションの速度

float angleOffset = 0;   // 円を動かす調整値
boolean isDarkMode = false; // トグルスイッチの状態
boolean showDebug = true;   // 画面すみに変数を表示するか（d キーで切り替え）

// 値が届いた行の●を一瞬大きくするため（0〜5 が可変抵抗、6 がトグルスイッチ）
int[] updatedFrame = new int[7]; // 最後に値が来たときの frameCount

void setup() {
  fullScreen(); // 全画面に表示
  //size(600, 600);
  colorMode(HSB, 360, 100, 100, 255); // 色の指定をHBSモードに
  noStroke();  // 円の枠は表示しない

  //printArray(Serial.list()); // 利用可能なポートを番号付きで確認（デバッグ用）
  // Arduino を繋がずに表示だけ確認したいときもあるので、失敗しても止めない
  try {
    myPort = new Serial(this, "/dev/cu.usbmodem101", 9600); // Arduino のポートを名前で指定（番号は環境で変わるため）
    myPort.bufferUntil('\n'); // 改行までのデータを待機
  } catch (Exception e) {
    println("Arduino に接続できませんでした。初期値のまま表示します: " + e.getMessage());
  }

  noCursor(); // カーソル非表示
}


void draw() {
  if (isDarkMode) {
    // ON のとき
    background(0, 0, 0); // 背景を黒くする
    blendMode(ADD); // 明るくなる色の混ぜ方モード
  } else {
    // OFF のとき
    background(0, 0, 100); // 背景を白くする
    blendMode(MULTIPLY); // 暗くなる色の混ぜ方モード
  }

  angleOffset += speed; // 速さを追加する
  translate(width / 2, height / 2); // 中心を画面の真ん中にする（デフォルトは左上）
  fill(hueValue, 80, 100, alphaValue); // 色を指定（色相, 彩度, 明度, 透明度）

  for (int i = 0; i < circleCount; i++) { // circleCountの数だけ繰り返す
    float angle = TWO_PI / circleCount * i + angleOffset; // 円周上に並べるために角度を計算
    float x = cos(angle) * distance;  // 中心から distance 分離れたX座標を計算
    float y = sin(angle) * distance;  // 中心から distance 分離れたX座標を計算

    circle(x, y, circleSize + (i % 2 == 0 ? 30 : -30)); // x, yの場所に円を描く大きさは偶数回目は+30、奇数回目は-30する
  }

  drawDebugInfo(); // 画面すみに変数の値を表示
}

void drawDebugInfo() {
  if (!showDebug) return; // 非表示なら何もしない

  pushStyle();      // 今の色やテキスト設定を退避
  resetMatrix();    // translate を解除して原点を画面左上に戻す
  blendMode(BLEND); // 文字が背景と混ざらないように通常の混ぜ方に戻す

  textSize(16);
  textAlign(LEFT, CENTER); // ●と文字の高さを揃える

  float x = 20;          // 左端の位置
  float y = 30;          // 1行目の位置
  float lineHeight = 26; // 行の間隔

  // 変数ごとに●の色を変えて識別できるようにする（色相, 彩度, 明度）
  drawDebugLine(x, y + lineHeight * 0, color(195, 50, 100), "isDarkMode", str(isDarkMode), 6);      // 水色
  drawDebugLine(x, y + lineHeight * 1, color(52, 95, 100),  "hueValue", nf(hueValue, 0, 1), 2);   // 黄色
  drawDebugLine(x, y + lineHeight * 2, color(130, 85, 80),  "alphaValue", nf(alphaValue, 0, 1), 3); // 緑
  drawDebugLine(x, y + lineHeight * 3, color(330, 65, 100), "speed", nf(speed, 0, 3), 5);      // ピンク
  drawDebugLine(x, y + lineHeight * 4, color(0, 85, 100),   "circleCount", str(circleCount), 0);     // 赤
  drawDebugLine(x, y + lineHeight * 5, color(220, 85, 100), "distance", nf(distance, 0, 1), 4);   // 青
  drawDebugLine(x, y + lineHeight * 6, color(285, 75, 95),  "circleSize", nf(circleSize, 0, 1), 1); // 紫

  popStyle(); // 退避した設定を戻す
}

void drawDebugLine(float x, float y, color dotColor, String label, String value, int slot) {
  // 直前(0.5秒以内)に値が来た行は●を大きくする
  boolean justUpdated = frameCount - updatedFrame[slot] < 30;

  fill(dotColor); // ●の色
  circle(x + 7, y, justUpdated ? 20 : 14); // 文字の手前に●を描く

  if (isDarkMode) {
    fill(0, 0, 100); // 暗い背景なので白い文字
  } else {
    fill(0, 0, 0);   // 明るい背景なので黒い文字
  }
  text(label, x + 24, y);        // ラベルの列
  text(": " + value, x + 140, y); // 値の列（X座標を固定して縦を揃える）
}

void serialEvent(Serial myPort) {
  // シリアルポートに利用可能なデータがあるかチェック
  int availableData = myPort.available();
  //println("Available data: " + availableData); // バッファ内のデータ量を表示

  if (availableData > 0) {
    // シリアルポートからデータを読み取る
    String data = myPort.readStringUntil('\n');
    if (data != null) {
      data = trim(data); // 前後の空白を削除
      //println("Received Data: " + data); // 受け取ったデータを表示
     
      String[] values = split(data, ','); // カンマで分割

      if (values.length == 2) { // [n, xx]の形のときのみ処理
        switch (values[0]) {
          case "T":
            isDarkMode = values[1].equals("1");
            record(6);
            break;
          case "0":
            circleCount = int(map(int(values[1]), 0, 1023, 1, 100));
            record(0);
            //println("circleCount: " + circleCount);
            break;
          case "1":
            circleSize = map(int(values[1]), 0, 1023, 31, 800);
            record(1);
            //println("circleSize: " + circleSize);
            break;
          case "2":
            hueValue = map(int(values[1]), 0, 1023, 0, 360);
            record(2);
            //println("hueValue: " + hueValue);
            break;
          case "3":
            alphaValue = map(int(values[1]), 0, 1023, 50, 255);
            record(3);
            //println("alphaValue: " + alphaValue);
            break;
          case "4":
            distance = map(int(values[1]), 0, 1023, 1, 500);
            record(4);
            //println("distance: " + distance);
            break;
          case "5":
            speed = map(int(values[1]),0 , 1023, 0.01, 0.5);
            record(5);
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

void record(int slot) {
  updatedFrame[slot] = frameCount; // いつ値が来たかを覚える
}

void keyPressed() {
  if (key == 'd' || key == 'D') { // d キーでデバッグ表示を切り替え
    showDebug = !showDebug;
  }
}

void mousePressed() {
  if (mouseButton == RIGHT) { // 右クリックなら終了
    exit();
  }
}
