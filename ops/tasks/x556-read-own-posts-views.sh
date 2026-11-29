#!/bin/bash
# x556（2026-11-29・読むだけ・$0）: 直近 7 日の表示が 3 万→23 万 2,000、プロフィールの訪問が 138→1,516 に増えたのに、フォロワーは 1 週間で +8 だけ。
# どの投稿（または返信）で表示が伸びたかと、プロフィールを見に来た人が見るもの（紹介文・固定の投稿）を読む。利用者がダイアログで「表示を伸ばした投稿と、フォローにつながらない理由を調べる」を選んだ。
# 何も押さない。他人のハンドルは伏せる。LLM 不使用。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x556-read-own-posts-views.md"; PORT="${CDP_PORT:-18810}"; W="$HOME/.openclaw/workspace"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{
echo "# 自分の投稿の表示回数と、プロフィールで見えるもの（$(date '+%Y-%m-%d %H:%M:%S') JST・読むだけ・\$0）"
cat > "$RDIR/.x556.cjs" <<'J'
const { chromium } = require(process.env.PWDIR + "/playwright-core");
const num = (s) => { if (!s) return 0; const m = String(s).replace(/,/g, "").match(/([\d.]+)\s*(万|K|M)?/); if (!m) return 0; let v = parseFloat(m[1]); if (m[2] === "万") v *= 10000; if (m[2] === "K") v *= 1000; if (m[2] === "M") v *= 1e6; return Math.round(v); };
async function collect(p, url, label) {
  await p.goto(url, { waitUntil: "domcontentloaded", timeout: 30000 });
  await p.waitForSelector("article", { timeout: 20000 }).catch(() => {});
  await p.waitForTimeout(3000);
  const seen = new Map();
  for (let i = 0; i < 14; i++) {
    const rows = await p.evaluate(() => [...document.querySelectorAll("article")].map(a => {
      const t = a.querySelector("time"); const link = t && t.closest("a");
      const g = a.querySelector('[role="group"]'); const al = g ? (g.getAttribute("aria-label") || "") : "";
      const own = !!(link && /\/heng_ji31590\/status\//.test(link.getAttribute("href") || ""));
      return { own, time: t ? t.dateTime : "", url: link ? link.getAttribute("href") : "", al,
        text: ((a.querySelector('[data-testid="tweetText"]') || {}).innerText || "").replace(/\n/g, " ").slice(0, 60),
        reply: /返信先|Replying to/.test(a.innerText.slice(0, 200)), pinned: /固定|Pinned/.test(a.innerText.slice(0, 40)), photos: a.querySelectorAll('[data-testid="tweetPhoto"]').length };
    }));
    for (const r of rows) if (r.own && r.url && !seen.has(r.url)) seen.set(r.url, r);
    const oldest = [...seen.values()].map(r => r.time).filter(Boolean).sort()[0];
    if (oldest && Date.now() - Date.parse(oldest) > 9 * 864e5) break;
    await p.mouse.wheel(0, 2400); await p.waitForTimeout(1800);
  }
  const list = [...seen.values()].filter(r => r.time && Date.now() - Date.parse(r.time) <= 8 * 864e5).map(r => {
    const g = (k) => { const m = r.al.match(new RegExp("([\\d,.]+\\s*(?:万|K|M)?)\\s*件の" + k)); return m ? num(m[1]) : 0; };
    return { ...r, views: g("表示"), likes: g("いいね"), rts: g("リポスト"), reps: g("返信"), bms: g("ブックマーク") };
  }).sort((a, b) => b.views - a.views);
  console.log("\n## " + label + "（直近 8 日・表示の多い順・" + list.length + " 件）\n```");
  list.slice(0, 25).forEach(x => console.log(String(x.views).padStart(7) + " 表示 ｜ いいね " + x.likes + " RT " + x.rts + " 返信 " + x.reps + " 保存 " + x.bms + " ｜ " + x.time.slice(5, 16) + (x.pinned ? " [固定]" : "") + (x.reply ? " [返信]" : "") + " 画像" + x.photos + " ｜ " + x.url.replace(/^.*status\//, "") + " ｜ " + x.text));
  const sum = list.reduce((s, x) => s + x.views, 0); console.log("合計 " + sum + " 表示（拾えた分だけ）");
  if (!list.length) console.log("（aria-label の例: " + JSON.stringify([...seen.values()].slice(0, 2).map(r => r.al)) + "）");
  console.log("```");
}
(async () => {
  const b = await chromium.connectOverCDP("http://127.0.0.1:" + process.env.PORT);
  const p = await b.contexts()[0].newPage();
  try {
    await p.goto("https://x.com/heng_ji31590", { waitUntil: "domcontentloaded", timeout: 30000 });
    await p.waitForSelector('[data-testid="UserName"]', { timeout: 20000 }).catch(() => {});
    await p.waitForTimeout(2500);
    const prof = await p.evaluate(() => ({
      name: ((document.querySelector('[data-testid="UserName"]') || {}).innerText || "").replace(/\n/g, " / "),
      bio: (document.querySelector('[data-testid="UserDescription"]') || {}).innerText || "（無い）",
      url: ((document.querySelector('[data-testid="UserUrl"]') || {}).innerText || ""),
      head: ((document.querySelector('[data-testid="UserProfileHeader_Items"]') || {}).innerText || "").replace(/\n/g, " / "),
      pinned: (() => { const a = [...document.querySelectorAll("article")].find(a => /固定|Pinned/.test(a.innerText.slice(0, 40))); if (!a) return "（固定の投稿は無い）"; const t = a.querySelector("time"); return (t ? t.dateTime : "") + " ｜ " + (((a.querySelector('[data-testid="tweetText"]') || {}).innerText || "").replace(/\n/g, " ").slice(0, 200)); })(),
    }));
    console.log("\n## プロフィール（訪問した人が最初に見るもの）\n```");
    console.log("名前: " + prof.name); console.log("紹介文: " + prof.bio.replace(/\n/g, " / ")); console.log("リンク: " + prof.url); console.log("その他: " + prof.head); console.log("固定の投稿: " + prof.pinned);
    console.log("```");
    await collect(p, "https://x.com/heng_ji31590", "投稿");
    await collect(p, "https://x.com/heng_ji31590/with_replies", "返信を含む");
  } catch (e) { console.log("失敗 " + e.message.slice(0, 200)); }
  await p.close(); process.exit(0);
})();
J
PWDIR="$PWDIR" PORT="$PORT" "$NODE_BIN" "$RDIR/.x556.cjs" 2>&1 | perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g' &
pid=$!; t0=$(date +%s); while kill -0 $pid 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge 200 ] && { kill $pid; echo "200 秒で打ち切った"; }; sleep 2; done
rm -f "$RDIR/.x556.cjs"
echo; echo "**読むだけ。何も押していない。LLM 不使用（\$0）。**"
} > "$OUT" 2>&1
grep -c '表示 ｜' "$OUT" | head -1
exit 0
