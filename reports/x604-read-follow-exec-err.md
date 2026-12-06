# フォローが押せていない理由（2026-12-06 14:59 JST・読むだけ・$0）

## 1. competitor-follower-follow.log の日ごと（✅ と ❌ exec err）
```
2026-11-23 ✅2 ❌15
2026-11-24 ✅0 ❌60
2026-11-25 ✅1 ❌37
2026-11-26 ✅3 ❌8
2026-11-27 ✅3 ❌13
2026-11-28 ✅0 ❌33
2026-11-29 ✅2 ❌23
2026-11-30 ✅1 ❌14
2026-12-01 ✅0 ❌29
2026-12-02 ✅5 ❌48
2026-12-03 ✅1 ❌13
2026-12-04 ✅0 ❌12
2026-12-05 ✅5 ❌7
2026-12-06 ✅2 ❌18
```

## 2. 「exec err」を出している行（競合スクリプト）
```
7: * filter: follow-handle.js 経由 (bio mutual-intent / follower-count range)
13:const { execSync } = require("child_process");
17:const FOLLOW_HANDLE = `${WS}/scripts/follow-handle.js`;
151:      const out = execSync(`/usr/local/bin/node ${FOLLOW_HANDLE} ${h}`, { encoding: "utf8", timeout: 240000, maxBuffer: 2*1024*1024 });
172:      log(`  @${h}: ❌ exec err`);
```

## 3. follow-handle.js の先頭（間隔の決まりを通す行・押さずに終わるときの出し方）
```
/* x352: X のアクションの間隔待ち（x-action-pacer）。空かなければ押さずに終わる */ { const _r=require("child_process").spawnSync(process.execPath,["/Users/ny/.openclaw/workspace/lib/x-action-pacer.cjs","until","follow","150"],{stdio:["ignore","ignore","inherit"]}); if(_r.status===3){console.log(JSON.stringify({ok:false,step:"paced",error:"X のアクションの間隔待ちで空かなかった（x-action-pacer）"}));process.exit(1);} }
```

## 4. 間隔の決まり（x-action-pacer.cjs）の『空かない』ときの返し方
```
1:// X のアクションの間隔と 30 分あたりの回数を、全ジョブで共有して数える（2026-10-26・シャドウバン対策）。
4:// 目安（@SakuyaAkiV の図・2026-10-24）: 返信＋投稿＋リポスト 25 回/30 分・いいね 20 回/30 分・フォロー 8 回/30 分。
5:// **ここの上限は目安の半分前後**にしてある。目安ちょうどを狙わない。
11://   p.check("follow")            → { ok, waitMs, reason }   見るだけ
12://   p.take("follow")             → { ok, waitMs, reason }   空いていれば記録して ok
13://   await p.waitTake("follow", 180000) → 最大 180 秒 待って取る。取れなければ ok:false
15:// CLI: node x-action-pacer.cjs until <type> [最大待ち秒]  … 空くまで待つだけ（記録しない）。空いたら exit 0、空かなければ exit 3
16://      node x-action-pacer.cjs wait <type> [最大待ち秒]   … 取れたら記録して exit 0、取れなければ exit 3
27:// type: { max: 30 分あたりの上限, gapMs: 前の回からあける最小の間隔 }
41:      const until = Date.now() + 50; while (Date.now() < until) {}
60://   ② その日の休憩: 昼（11:30〜13:30 に始まり 30〜90 分）・夕方（17:30〜20:00 に始まり 40〜120 分）・半分の日はもう 1 回（20〜60 分）
62://   ④ まとまり: 2〜4 件を数分おきに押したら、20〜75 分は離れる（人はアプリを開いて何件か触って閉じる）
63://   ⑤ まとまりの中の間隔も一様にしない（中央 4 分・2〜15 分の偏った分布）
64:// JST 0〜7 時はどの日も必ず押さない（①より強い）。投稿（tweet）は対象外（予約の告知と返信を止めない）
99:  if (t < p.start) return { ok: false, waitMs: (p.start - t) * MIN, reason: `その日の始まり（${hm(p.start)}）前` };
100:  if (t >= p.end) { const q = dayPlan(now + DAY_MS); return { ok: false, waitMs: Math.max(MIN, base + DAY_MS + q.start * MIN - now), reason: `その日の終わり（${hm(p.end)}）より後` }; }
101:  for (const [a, b] of p.breaks) if (t >= a && t < b) return { ok: false, waitMs: (b - t) * MIN, reason: `休憩中（${hm(a)}〜${hm(b)}）` };
102:  return { ok: true };
109:  // いまのまとまりが何件目か（15 分より短い間隔でつながっている数）
137:  const w = j._wait || {}, m = me(), g = groupOf(type);
149:  if (!L) return { ok: true, waitMs: 0, reason: "対象外" };
152:    if (h >= QUIET.fromHour && h < QUIET.toHour) return { ok: false, waitMs: msUntilQuietEnds(now), reason: `${type}: 深夜（JST ${QUIET.fromHour}〜${QUIET.toHour} 時）は押さない` };
154:  if (HUMAN.types.includes(type)) { const a = awake(now); if (!a.ok) return { ok: false, waitMs: a.waitMs, reason: `${type}: ${a.reason}` }; }
155:  // フォローと解除は合わせて数える（同じ 30 分に混ぜて固めない・2026-11-14）
159:    if (w30.length >= COMBINED.max) return { ok: false, waitMs: WINDOW_MS - (now - w30[0]) + 1000, reason: `フォロー＋解除: 30 分で ${w30.length} 回（合わせて上限 ${COMBINED.max}�
162:      if (since < g) return { ok: false, waitMs: g - since, reason: `${type}: 前の回（フォロー・解除のどちらか）から ${Math.round(since / 1000)} 秒（今回は ${Math.round(g /
166:    if (ls.length) { const g = humanGap("like", ls, now), since = now - ls[ls.length - 1]; if (since < g) return { ok: false, waitMs: g - since, reason: `like: 前の回から ${Math.round(since /
171:    if (since < L.gapMs) return { ok: false, waitMs: L.gapMs - since, reason: `${type}: 前の回から ${Math.round(since / 1000)} 秒（${L.gapMs / 1000} 秒 あける）` };
173:  if (xs.length >= L.max) return { ok: false, waitMs: WINDOW_MS - (now - xs[0]) + 1000, reason: `${type}: 30 分で ${xs.length} 回（上限 ${L.max}）` };
174:  if (HUMAN.types.includes(type)) { const x = ahead(j, type, now); if (x) return { ok: false, waitMs: 20000, reason: `${type}: 先に並んでいるジョブ（優先 ${x.pri}）がある` }; }
175:  return { ok: true, waitMs: 0, reason: "" };
193:  if (j._wait) for (const [id, x] of Object.entries(j._wait)) if (!x || !alive(x.pid) || now - x.since > 40 * MIN) delete j._wait[id];
195:// 並ぶ（waitTake の間だけ）。優先の高いジョブが並んでいる間は、低いジョブは取れない
198:  try { const j = read(); trim(j, now); j._wait = j._wait || {}; const m = me();
199:    if (on) { if (!j._wait[m.id]) j._wait[m.id] = { pid: m.pid, pri: m.pri, g: groupOf(type), since: now }; } else delete j._wait[m.id];
205:  if (!LIMITS[type]) return { ok: true, waitMs: 0, reason: "対象外" };
207:  if (!lock()) return { ok: false, waitMs: 5000, reason: "台帳のロックが取れない" };
212:    if (r.ok) { (j[type] = j[type] || []).push(now); if (j._wait) delete j._wait[me().id]; write(j); shadow(type, now); }
217:async function waitTake(type, maxWaitMs) {
225:      if (r.waitMs > left) return r;
```

## 5. 競合フォロワー経由の直近の実行（開始〜終了の行）
```
[2026-12-05T02:47:41.956Z] scraped 23 followers from @<伏せ>
scraped 23 followers from @<伏せ>
[2026-12-05T03:02:24.629Z] === end: 3/14 OK ===
=== end: 3/14 OK ===
[2026-12-05T12:03:45.132Z] === competitor-follower start: target=@<伏せ> (day-rotation index=0/3) cap=20 ===
=== competitor-follower start: target=@<伏せ> (day-rotation index=0/3) cap=20 ===
[2026-12-05T12:04:05.249Z] scraped 23 followers from @<伏せ>
scraped 23 followers from @<伏せ>
[2026-12-05T12:14:59.295Z] === end: 2/12 OK ===
=== end: 2/12 OK ===
[2026-12-06T03:33:16.784Z] === competitor-follower start: target=@<伏せ> (day-rotation index=1/3) cap=20 ===
=== competitor-follower start: target=@<伏せ> (day-rotation index=1/3) cap=20 ===
[2026-12-06T03:33:37.857Z] scraped 23 followers from @<伏せ>
scraped 23 followers from @<伏せ>
[2026-12-06T03:46:59.739Z] === end: 2/20 OK ===
=== end: 2/20 OK ===
```

## 6. hashtag-follow の候補が 0 件の理由（trend-detect の出力）
```
7: *   1. trend-detect.js を実行 (or キャッシュから直近 candidates 取得)
18:const { execSync } = require("child_process");
21:const TREND_DETECT = `${WS}/scripts/trend-detect.js`;
94:  // 1. trend-detect 実行
97:    detectOut = execSync(`/usr/local/bin/node ${TREND_DETECT}`, { encoding: "utf8", maxBuffer: 32 * 1024 * 1024, timeout: 420000 });
99:    log(`trend-detect failed: ${e.message} | stderr: ${(e.stderr||"").toString().slice(0,500)}`);
102:  let candidates = [];
105:    candidates = o.candidates || [];
107:    log(`trend-detect output parse failed`); process.exit(3);
109:  log(`trend candidates: ${candidates.length}`);
111:  // 2. authors unique + 除外
115:  for (const c of candidates) {
123:  log(`unique new authors: ${targets.length}`);
139:  log(`picks: ${picks.length} authors`);
draft-trend.sh
draft-via-slack-trend.js
draft-via-slack-trend.js.bak.20260517-thread
draft-via-slack-trend.js.bak.20260524-image-upload
draft-via-slack-trend.js.bak.20260608-sched
[2026-12-05T08:03:26.501Z] trend candidates: 0
trend candidates: 0
[2026-12-05T08:03:26.514Z] unique new authors: 0
unique new authors: 0
[2026-12-05T08:03:26.519Z] picks: 0 authors
picks: 0 authors
[2026-12-06T03:45:59.520Z] trend candidates: 1
trend candidates: 1
[2026-12-06T03:45:59.537Z] unique new authors: 0
unique new authors: 0
[2026-12-06T03:45:59.544Z] picks: 0 authors
picks: 0 authors
```
