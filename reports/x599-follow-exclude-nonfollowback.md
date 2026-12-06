# フォローの除外を足す（2026-12-06 14:43 JST・$0）
```
バックアップ: .openclaw/workspace/scripts/follow-handle.js.bak-x599
OK 既定値: process.env.FOLLOW_MIN_RATIO || "0" → process.env.FOLLOW_MIN_RATIO || "0.7"
OK 既定値: process.env.FOLLOW_MAX_FOLLOWERS || 50000 → process.env.FOLLOW_MAX_FOLLOWERS || 4999
OK 既定値: process.env.FOLLOW_NAME_FILTER || "log" → process.env.FOLLOW_NAME_FILTER || "on"
OK 置き換えを書いた（一時ファイル）
置き換えた（構文 OK）
```

## 入れたあとの該当行
```
26:// FOLLOW_NAME_FILTER=log(既定) 記録するだけでフォローは止めない / on 弾く / off 何もしない
28:const NAME_FILTER_MODE = process.env.FOLLOW_NAME_FILTER || "on";
102:  const maxFollowers = Number(process.env.FOLLOW_MAX_FOLLOWERS || 4999); // 2026-11-21 x531: フォロー返しの率が低い大きいアカウントを外す
111:    if (ratio < Number(process.env.FOLLOW_MIN_RATIO || "0.7")) {
183:  // x599: フォローバックしてくれない種類（企業・公式・球団・メディア・著名人・インフルエンサー）を、名前と自己紹介から弾く
191:    if (m1) return { ok: false, reason: "x599: 企業・公式・メディア系（" + m1[0] + "）はフォロバが期待できない", phase };
193:    if (m2 && !wantsBack) return { ok: false, reason: "x599: 著名人・インフルエンサー系（" + m2[0] + "）はフォロバが期待できない", phase };
```

## 戻すとき
```bash
cp -p "/Users/ny/.openclaw/workspace/scripts/follow-handle.js.bak-x599" "/Users/ny/.openclaw/workspace/scripts/follow-handle.js"
```
