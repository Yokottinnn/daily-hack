# mutual-prune のボタン判定を直す（2026-12-07 00:49 JST・$0）

## 1. スクリプトに待ちと開き直しを足す
```
バックアップ: .openclaw/workspace/scripts/mutual-prune.js.bak-x630
OK 置き換えを書いた（一時ファイル）
置き換えた（構文 OK）
```

## 2. 1 回だけ走らせる（解除は上限 2 件・間隔の決まりのまま）
```
  kickstart rc=0
 state = running
 runs = 6
 state = active
 state = active
```

## 戻すとき
```bash
cp -p "/Users/ny/.openclaw/workspace/scripts/mutual-prune.js.bak-x630" "/Users/ny/.openclaw/workspace/scripts/mutual-prune.js"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。**
