# follow-balance の一覧の拾い方を直す（2026-12-05 22:32 JST・$0）

## 1. 直す前の一覧
```
at 2026-12-05T11:39:03.600Z following 684 followers 852
```

## 2. 置き換え
```
バックアップ: .openclaw/workspace/scripts/follow-balance.js.bak-x588
OK 置き換えを書いた（一時ファイル）
置き換えた（構文 OK）
```

## 3. 一覧だけ集める（MODE=collect・解除はしない・235 秒で打ち切り）
```
終了 rc=0
[2026-12-05T13:32:27.542Z] === follow-balance start (dry=false min=30 max=60 grace=7d inactive=30d big=5000) ===
[2026-12-05T13:33:21.824Z] フォロー中: 689 件（52 秒）
[2026-12-05T13:34:20.471Z] フォロワー: 855 件（59 秒）
[2026-12-05T13:34:20.474Z] 一覧を書いた: follow-balance-lists.json
[2026-12-05T13:34:20.474Z] === MODE=collect なのでここで終わる（判定はしない） ===
```

## 4. 直したあとの一覧
```
at 2026-12-05T13:34:20.472Z following 689 followers 855
following のうち、フォローしていないと覚えている数: 165
```

## 戻すとき
```bash
cp -p "/Users/ny/.openclaw/workspace/scripts/follow-balance.js.bak-x588" "/Users/ny/.openclaw/workspace/scripts/follow-balance.js"
```
