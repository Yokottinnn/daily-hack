#!/usr/bin/env node
// x-schedule.mjs — 作戦室の「投稿予定カレンダー」用に、Mac のキュー（post_queue.json）から予約・予定の投稿を書き出す。
// 読むだけ・LLM 不使用（$0）。出力: { generated, posts:[{ id, scheduled_at（JST・未定は null）, kind, slug, text（先頭 40 字）, status }] }
// 公開ブランチ（ops/heartbeat）に出るので、DM・返信の中身・秘密は出さない（kind が dm・reply・comment のものは除く）。
// 使い方: node x-schedule.mjs <queue.json> <out.json>
import fs from "node:fs";
const [qp, out] = process.argv.slice(2);
if (!qp || !out) { console.error("usage: x-schedule.mjs <queue.json> <out.json>"); process.exit(2); }
const q = JSON.parse(fs.readFileSync(qp, "utf8"));
const rows = Array.isArray(q) ? q : (q.queue || q.items || q.posts || []);
const now = Date.now();
const WEEK = 7 * 86400e3;
const jst = (t) => { const d = new Date(new Date(t).getTime() + 9 * 3600e3); return d.toISOString().slice(0, 19) + "+09:00"; };
const posts = [];
for (const r of rows) {
  if (!r || !r.id) continue;
  const kind = String(r.kind || "");
  // 2026-12-12 利用者「自ら投稿した文章だけの投稿スケジュールにして。他人の投稿への返信をカレンダーに含めないで」。
  // 他人の投稿へのコメント（kind が comment・id が comment- で始まる）も除く。カレンダーに出すのは自分の投稿（thread など）だけ
  if (/dm|reply|comment/i.test(kind) || /^comment-/i.test(String(r.id))) continue;
  const status = String(r.status || "");
  const when = r.scheduled_at || r.posted_at || null;
  const t = when ? new Date(when).getTime() : NaN;
  const live = /pending|awaiting|scheduled|approved/i.test(status) && Number.isFinite(t) && t >= now - 3600e3;
  const recent = /posted/i.test(status) && Number.isFinite(t) && now - t <= WEEK;
  if (!live && !recent) continue;
  const text = String((r.thread_chain && r.thread_chain[0] && r.thread_chain[0].text) || r.text || "").replace(/\s+/g, " ").trim();
  posts.push({
    id: r.id,
    scheduled_at: when ? jst(when) : null,
    kind,
    slug: String(r.id).replace(/^(x-)?(blog-|news-)?/, "").slice(0, 60),
    text: text.slice(0, 40),
    status: /posted/i.test(status) ? "posted" : (r.auto_publish === false && /awaiting/i.test(status) ? "reserved" : status),
  });
}
posts.sort((a, b) => String(a.scheduled_at || "9").localeCompare(String(b.scheduled_at || "9")));
const o = { generated: new Date().toISOString(), posts };
JSON.parse(JSON.stringify(o));
fs.writeFileSync(out + ".tmp", JSON.stringify(o, null, 2));
fs.renameSync(out + ".tmp", out);
console.log("x-schedule: " + posts.length + " 件");
