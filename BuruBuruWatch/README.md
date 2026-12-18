# ぶるぶるウォッチ

画面いっぱいに現在時刻を表示し、秒の切り替わりに合わせて振動するiPhoneアプリです（iOS 18以上）。

| タイミング | 振動 |
| --- | --- |
| 毎秒 | 小さく短い「トン」 |
| 10秒・20秒・40秒・50秒 | 少し強め |
| 30秒 | 強い |
| 0秒（1分ごと） | 長めの強い「ブーッ」 |

- 「振動」ボタンで振動をすべてオン/オフ
- 「毎秒」ボタンで毎秒の小さい振動だけをオン/オフ（10秒・30秒・0秒は鳴ります）
- アプリを表示している間は自動ロックしません

## 動かしかた

1. Mac で `BuruBuruWatch.xcodeproj` をダブルクリックして Xcode（16以上）で開く
2. 左の一覧でいちばん上の **BuruBuruWatch** → TARGETS の **BuruBuruWatch** → **Signing & Capabilities** を開く
3. **Team** で自分の Apple アカウントを選ぶ
4. **Bundle Identifier** の `com.example.buruburuwatch` を、自分だけの名前（例: `com.自分の名前.buruburuwatch`）に変える
5. iPhone をケーブルでつなぎ、上部の実行先で iPhone を選んで ▶︎ ボタンで実行

振動はシミュレーターでは確認できません。実機で試してください。

## ファイル構成

```
BuruBuruWatch/
├── App/BuruBuruWatchApp.swift   アプリの入口
├── Clock/ClockTime.swift        時刻 → 「時:分:秒」の文字
├── Views/
│   ├── ContentView.swift        画面全体。設定・振動・自動ロックの管理
│   ├── ClockFaceView.swift      大きな時刻表示
│   └── ControlBar.swift         振動・毎秒の切り替えボタン
└── Haptics/
    ├── TickRule.swift           何秒にどの振動を鳴らすか
    ├── HapticPatterns.swift     4種類の振動パターン（強さはここで調整）
    ├── SecondBoundary.swift     次の秒の切り替わり時刻の計算
    └── HapticMetronome.swift    切り替わりぴったりに振動を鳴らす
```

### 秒ぴったりに振動させるしくみ

秒が切り替わる0.2秒前にタイマーで起き、切り替わりまでの残り時間を Core Haptics の時間軸に直して
`player.start(atTime:)` で切り替わりの瞬間に鳴るよう予約しています。
毎回端末の時計から次の切り替わりを計算し直すので、長時間使ってもずれがたまりません。
