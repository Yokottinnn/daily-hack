# 『未フォロー』の覚えを直す（2026-12-05 23:41 JST・$0）

## 1. 覚えを空にする
```
バックアップ: .openclaw/workspace/data/follow-balance-notfollowing.json.bak-x591（496 件）
空にした
```

## 2. 『無い』と決める前にもう一度待つ
```
OK 置き換えを書いた（一時ファイル）
置き換えた（構文 OK）
```

## 3. follow-balance を 1 回走らせる
```
kickstart rc=0
```

## 戻すとき
```bash
cp -p "/Users/ny/.openclaw/workspace/data/follow-balance-notfollowing.json.bak-x591" "/Users/ny/.openclaw/workspace/data/follow-balance-notfollowing.json"; cp -p "/Users/ny/.openclaw/workspace/scripts/follow-balance.js.bak-x591" "/Users/ny/.openclaw/workspace/scripts/follow-balance.js"
```
