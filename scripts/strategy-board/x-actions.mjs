#!/usr/bin/env node
// x-actions.mjs — 作戦室の「X の動き（日別）」用に、フォロー・解除・コメントの実数を一次情報から日別に数える（2026-12-12・利用者「フォローと解除の実数は優先順位高く。作戦室に実際に記録する仕組みを」）。
// 読むだけ・LLM 不使用（$0）。公開ブランチ（ops/heartbeat）に出るので、ハンドル・本文は出さない（件数だけ）。
// 一次情報: ① followed.json（こちらから押したフォロー・source 別）② follow-balance.log の「=== 外した: N 件」③ mutual-prune.log の「mutual-prune done: N 件」④ post_queue.json（id が comment- で posted のもの・x_tweet_id あり）
// 使い方: node x-actions.mjs <workspace dir> <out.json>
import fs from "node:fs";
import path from "node:path";
const [W, out] = process.argv.slice(2);
if (!W || !out) { console.error("usage: x-actions.mjs <workspace> <out.json>"); process.exit(2); }
const jst = (t) => new Date(new Date(t).getTime() + 9 * 3600e3).toISOString().slice(0, 10);
const days = {};
const D = (d) => (days[d] = days[d] || { follow: 0, follow_by: {}, unfollow: 0, unfollow_by: {}, comment: 0 });
const note = [];
// ① フォロー
try {
  const j = JSON.parse(fs.readFileSync(path.join(W, "data/followed.json"), "utf8")); const m = j.followed || j;
  for (const v of Object.values(m)) { const t = v && (v.at || v.ts || v.followed_at); if (!t) continue; const d = jst(t); const e = D(d); e.follow++; const s = (v && (v.source || v.via || v.route || v.from)) || "不明"; e.follow_by[s] = (e.follow_by[s] || 0) + 1; }
} catch (e) { note.push("followed.json: " + String(e).slice(0, 80)); }
// ② ③ 解除
const logLines = (f) => { try { return fs.readFileSync(path.join(W, "logs", f), "utf8").split("\n"); } catch (e) { note.push(f + ": " + String(e).slice(0, 60)); return []; } };
const seen = new Set();
for (const l of logLines("follow-balance.log")) { const m = l.match(/^\[(\d{4}-\d\d-\d\d)T[^\]]*\].*=== 外した: (\d+) 件/); if (!m || seen.has(l)) continue; seen.add(l); const e = D(m[1]); e.unfollow += +m[2]; e.unfollow_by["follow-balance"] = (e.unfollow_by["follow-balance"] || 0) + +m[2]; }
for (const l of logLines("mutual-prune.log")) { const m = l.match(/^\[(\d{4}-\d\d-\d\d)T[^\]]*\].*mutual-prune done: (\d+) 件/); if (!m) continue; const e = D(m[1]); e.unfollow += +m[2]; e.unfollow_by["mutual-prune"] = (e.unfollow_by["mutual-prune"] || 0) + +m[2]; }
// ④ コメント
let lastComment = null;
try {
  const q = JSON.parse(fs.readFileSync(path.join(W, "data/post_queue.json"), "utf8")); const rows = Array.isArray(q) ? q : (q.queue || q.items || q.posts || []);
  for (const r of rows) { if (!r || r.status !== "posted" || !r.x_tweet_id || !/^comment-/.test(String(r.id))) continue; const t = r.posted_at || r.created_at; if (!t) continue; D(jst(t)).comment++; if (!lastComment || t > lastComment) lastComment = t; }
} catch (e) { note.push("post_queue.json: " + String(e).slice(0, 80)); }
// 直近 30 日を、0 の日も含めて並べる（止まった日が見えるように）
const today = jst(Date.now()); const list = [];
for (let i = 29; i >= 0; i--) { const d = jst(Date.parse(today + "T12:00:00+09:00") - i * 86400e3); const e = days[d] || { follow: 0, follow_by: {}, unfollow: 0, unfollow_by: {}, comment: 0 }; list.push({ date: d, ...e }); }
const res = { generated: new Date().toISOString(), today, last_comment_at: lastComment, days: list, notes: note };
fs.writeFileSync(out, JSON.stringify(res, null, 1));
console.log("x-actions: " + list.length + " 日 / 直近 7 日のフォロー " + list.slice(-7).reduce((a, x) => a + x.follow, 0) + "・解除 " + list.slice(-7).reduce((a, x) => a + x.unfollow, 0) + "・コメント " + list.slice(-7).reduce((a, x) => a + x.comment, 0));
