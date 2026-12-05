#!/usr/bin/env node
// 作戦室の「成果報酬つき比較記事の観察」（snapshot/latest の compare）を作る。AI 不使用・$0。
// 2026-12-05 利用者「直近であまり記事がアップロードされていない気がするのと、過去に作った記事の
// 適切なリライトや状況観察ができていない気がする」で足した。build-snapshot.mjs が毎朝呼ぶ。
//
// 比較記事 = isPR: true かつ category に comparisons を含む記事。
// 数字の出どころは build-snapshot が既に持っているもの（記事のフロントマター・GSC の pages_cur / pages_prev・Cloudflare の読者）だけ。
// 取れない数字は null にして、作戦室は「取れていない」と出す（推測で埋めない・最上位ルール 11）。
import fs from 'node:fs';

const DAY = 864e5;
const ymd = (s) => new Date(s + 'T00:00:00Z');
const addDays = (s, n) => new Date(ymd(s).getTime() + n * DAY).toISOString().slice(0, 10);
const diffDays = (a, b) => Math.round((ymd(a) - ymd(b)) / DAY); // a - b
const mondayOf = (s) => addDays(s, -((ymd(s).getUTCDay() + 6) % 7));

// docs/rewrite-log.md の表（記事ごとの「直す前」の数字）を読む。節ごとの「見る日: **YYYY-MM-DD 以降**」も拾う
export function parseRewriteLog(text) {
  const rows = [];
  let section = null, watch = null, secStart = 0;
  const flush = () => { if (watch) for (let i = secStart; i < rows.length; i++) rows[i].watchFrom = watch; };
  for (const line of String(text || '').split('\n')) {
    if (/^##\s/.test(line)) { flush(); watch = null; secStart = rows.length; section = line.replace(/^##\s*/, '').trim(); continue; }
    const w = line.match(/見る日[:：]\s*\**\s*(\d{4}-\d{2}-\d{2})/);
    if (w) { watch = w[1]; continue; }
    const m = line.match(/^\|\s*`([a-z0-9-]+)`\s*\|\s*([^|]*)\|\s*([^|]*)\|\s*(\d{4}-\d{2}-\d{2})\s*\|/);
    if (!m) continue;
    const num = (v) => { const x = String(v).replace(/,/g, '').match(/(\d+(?:\.\d+)?)/); return x ? Number(x[1]) : null; };
    rows.push({ slug: m[1], beforeI: num(m[2]), beforeP: num(m[3]), date: m[4], section, watchFrom: null });
  }
  flush();
  return rows;
}

export function buildCompare({ posts, articles, gscCur, gscPrev, gscWindow, jstToday, rewriteLog, hist, readersPrev, readersPrevDays }) {
  const cmpPosts = posts.filter((p) => p.isPR && (p.cats || []).includes('comparisons'));
  const art = new Map(articles.map((a) => [a.slug, a]));
  const cur = new Map((gscCur || []).map((r) => [r.slug, r]));
  const prev = new Map((gscPrev || []).map((r) => [r.slug, r]));
  const out = { n: cmpPosts.length, today: jstToday, definition: 'isPR: true かつ category に comparisons を含む記事' };

  // (a) 公開のペース。まだ公開日が来ていない（予約）記事は数えない
  const live = cmpPosts.filter((p) => p.published && p.published <= jstToday);
  const pubs = live.map((p) => p.published).sort();
  const last = live.slice().sort((a, b) => b.published.localeCompare(a.published))[0] || null;
  const weekStart = mondayOf(jstToday);
  const weeks = [];
  for (let k = 7; k >= 0; k--) {
    const from = addDays(weekStart, -7 * k), to = addDays(from, 6);
    weeks.push({ week: from, n: pubs.filter((d) => d >= from && d <= to).length, partial: to > jstToday });
  }
  out.pace = {
    weeks,
    last: last ? { slug: last.slug, title: last.title, date: last.published } : null,
    gapDays: last ? diffDays(jstToday, last.published) : null,
    published28: pubs.filter((d) => diffDays(jstToday, d) < 28).length,
    scheduled: cmpPosts.filter((p) => p.published > jstToday).map((p) => ({ slug: p.slug, title: p.title, date: p.published })).sort((a, b) => a.date.localeCompare(b.date)),
    stopped: last ? diffDays(jstToday, last.published) >= 7 : null,
  };
  // ブログ全体（比較記事以外も含む）の最後の公開日。比較記事だけ止まっているのか、ブログ全体が止まっているのかの見分け
  const allLive = posts.filter((p) => p.published && p.published <= jstToday).sort((a, b) => b.published.localeCompare(a.published))[0];
  out.pace.lastAny = allLive ? { slug: allLive.slug, title: allLive.title, date: allLive.published, gapDays: diffDays(jstToday, allLive.published) } : null;

  // (b) 公開後に更新した本数（updatedDate が公開日より後のもの）
  const upd = live.filter((p) => p.updatedOnly && p.updatedOnly > p.published);
  out.updated = {
    total: upd.length, of: live.length,
    last28: upd.filter((p) => diffDays(jstToday, p.updatedOnly) < 28).length,
    never: live.length - upd.length,
    latest: upd.slice().sort((a, b) => b.updatedOnly.localeCompare(a.updatedOnly)).slice(0, 3).map((p) => ({ slug: p.slug, title: p.title, date: p.updatedOnly })),
  };

  // (c) 公開から 14 日以上たつのに、直近 28 日の検索表示が 0 の記事
  const rewritten = new Map(parseRewriteLog(rewriteLog).map((r) => [r.slug, r.date]));
  const zero = live.filter((p) => diffDays(jstToday, p.published) >= 14 && !(cur.get(p.slug)?.i > 0))
    .map((p) => {
      const a = art.get(p.slug) || {};
      return { slug: p.slug, title: p.title, pub: p.published, days: diffDays(jstToday, p.published), updated: p.updatedOnly && p.updatedOnly > p.published ? p.updatedOnly : null, i90: a.i90 || 0, h28: a.h28 ?? null, aff: p.aff || 0 };
    }).sort((a, b) => b.days - a.days);
  out.zero14 = { n: zero.length, of: live.length, rows: zero };

  // (d) 順位 10〜30 位で表示がある記事（次のリライト候補）。表示の多い順
  const cand = live.map((p) => ({ p, c: cur.get(p.slug) })).filter((x) => x.c && x.c.i > 0 && x.c.p >= 10 && x.c.p <= 30)
    .sort((a, b) => b.c.i - a.c.i)
    .map((x) => ({ slug: x.p.slug, title: x.p.title, i28: x.c.i, c28: x.c.c, p28: x.c.p, rewritten: rewritten.get(x.p.slug) || null }));
  out.candidates = { n: cand.length, notYet: cand.filter((r) => !r.rewritten).length, rows: cand.slice(0, 40) };

  // (e) docs/rewrite-log.md の記事ごとに、直す前とそのときの数字を並べる。見る日（節ごと）より前は比べない
  const log = parseRewriteLog(rewriteLog);
  out.rewrites = {
    window: gscWindow || null,
    rows: log.map((r) => {
      const a = art.get(r.slug), c = cur.get(r.slug);
      const watchFrom = r.watchFrom || addDays(r.date, 14);
      return {
        slug: r.slug, title: (a && a.title) || r.slug, date: r.date, watchFrom, section: r.section,
        beforeI: r.beforeI, beforeP: r.beforeP,
        nowI: gscCur ? (c ? c.i : 0) : null, nowP: c ? c.p : null,
        ready: jstToday >= watchFrom, // 見る日が来た（GSC の窓も見る日以降にそろっているかは windowTo で判断）
        windowAfter: !!(gscWindow && gscWindow.to && gscWindow.from && gscWindow.from > r.date), // 直した日より後の 28 日がそろったら true
      };
    }),
  };

  // (f) 比較記事全体の検索クリック・表示・読者の合計。前の 28 日（GSC の pages_prev）と、前の週（hist に積んだ値）との差
  const sumOf = (m, k) => live.reduce((s, p) => s + (m.get(p.slug)?.[k] || 0), 0);
  const readersNow = live.every((p) => art.get(p.slug)?.h28 != null) ? live.reduce((s, p) => s + (art.get(p.slug)?.h28 || 0), 0) : null;
  const totals = { clicks28: sumOf(cur, 'c'), imp28: sumOf(cur, 'i'), readers28: readersNow, n: live.length };
  const prevTotals = gscPrev && gscPrev.length ? { clicks28: sumOf(prev, 'c'), imp28: sumOf(prev, 'i'), readers28: readersPrev ?? null, readersDays: readersPrevDays || 0 } : null;
  const weekAgoDate = addDays(jstToday, -7);
  const h = hist && hist.days && hist.days[weekAgoDate] && hist.days[weekAgoDate].cmp ? hist.days[weekAgoDate].cmp : null;
  out.totals = { ...totals, prev28: prevTotals, weekAgo: h ? { date: weekAgoDate, ...h } : null, weekAgoNote: h ? null : `1 週前（${weekAgoDate}）の記録がまだ無い（この集計を積み始めた日から 7 日たつと出る）` };
  return out;
}

if (import.meta.url === `file://${process.argv[1]}`) {
  console.log(JSON.stringify(parseRewriteLog(fs.readFileSync(process.argv[2] || 'docs/rewrite-log.md', 'utf8')), null, 1));
}
