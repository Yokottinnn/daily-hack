# incoming-reply-watcher.js を読む（2026-12-15 21:01:09 JST・読むだけ）

- 行数: 272

## 関数と主な見出し
```
23:function log(s) { try { fs.appendFileSync(LOG_PATH, `[${new Date().toISOString()}] ${s}\n`); } catch {}; console.log(s); }
25:function slackPost(text) {
35:function loadState() {
42:function saveState(s) {
54:- 攻撃的・上から目線NG、ハッカー子のドヤ顔は保ちつつ親しみやすく
78:async function generateAutoReply(originalPostText, incomingReply) {
105:async function main() {
171:      log(`  daily cap reached, skipping rest`);
174:    // Skip too short replies (likely 顔文字 or spam)
175:    if (r.text.length < 5) { log(`  skip @${r.author}: text too short`); continue; }
179:      log(`  skip @${r.author}: already auto-replied within 24h`);
211:        // follow-handle.js 経由、既 follow なら skip される、失敗してもメイン flow 続行
232:            log(`    👤 follow skip/fail: ${followRes.reason || followRes.error || "unknown"}`);
```

## 『generated』と『skip』の周り
```
  const state = loadState();
  const seen = new Set(state.seen_reply_ids);
  // Count today's auto-replies
  const today = new Date().toISOString().slice(0, 10);
  const todayAutoReplies = state.auto_replies.filter(a => a.posted_at && a.posted_at.startsWith(today)).length;
  log(`today's auto-replies: ${todayAutoReplies} / ${DAILY_AUTO_REPLY_CAP}`);

  const browser = await chromium.connectOverCDP(CDP_URL, { timeout: 15000 });
  const ctx = browser.contexts()[0];
  const page = await ctx.newPage();
  const newReplies = [];

  for (const post of recent) {
    const url = `https://x.com/${X_USERNAME}/status/${post.x_tweet_id}`;
    try {
      await page.goto(url, { waitUntil: "domcontentloaded", timeout: 20000 });
      await page.waitForTimeout(2500);
      const replies = await page.$$eval('article', (articles, ownUsername) => {
        const out = [];
        for (let i = 1; i < articles.length; i++) {
          const a = articles[i];
          const link = a.querySelector('a[href*="/status/"]');
          const u = link?.getAttribute("href") || "";
          const m = u.match(/\/([^\/]+)\/status\/(\d+)/);
          if (!m) continue;
          if (m[1] === ownUsername) continue;
          const textEl = a.querySelector('[data-testid="tweetText"]');
          const text = textEl ? textEl.innerText.slice(0, 300) : "";
          const time = a.querySelector('time')?.getAttribute("datetime") || "";
          out.push({ author: m[1], reply_id: m[2], text, time, reply_url: `https://x.com/${m[1]}/status/${m[2]}` });
        }
        return out;
      }, X_USERNAME);
      for (const r of replies) {
        if (seen.has(r.reply_id)) continue;
        newReplies.push({ to_post_id: post.id, to_tweet_id: post.x_tweet_id, to_post_text: post.text || (post.thread_chain?.[0]?.text || ""), ...r });
        seen.add(r.reply_id);
      }
    } catch (e) {
      log(`  ${post.id}: ${e.message}`);
    }
    await page.waitForTimeout(800);
  }
  await page.close();
  await browser.close();

  if (newReplies.length === 0) { log("no new replies"); state.seen_reply_ids = [...seen].slice(-500); saveState(state); return; }
  log(`${newReplies.length} NEW replies, auto-reply attempting`);

  let postedCount = 0;
  const autoReplyResults = [];
  for (const r of newReplies) {
    if (todayAutoReplies + postedCount >= DAILY_AUTO_REPLY_CAP) {
      log(`  daily cap reached, skipping rest`);
      break;
    }
    // Skip too short replies (likely 顔文字 or spam)
    if (r.text.length < 5) { log(`  skip @${r.author}: text too short`); continue; }
    // Skip if already replied to this author in last 24h
    const lastReplied = state.replied_authors_24h[r.author];
    if (lastReplied && Date.now() - new Date(lastReplied).getTime() < 24 * 3600 * 1000) {
      log(`  skip @${r.author}: already auto-replied within 24h`);
      continue;
    }

    log(`  generating reply to @${r.author}: "${r.text.slice(0,60).replace(/\n/g," ")}..."`);
    let replyData;
    try { replyData = await generateAutoReply(r.to_post_text, r); }
    catch (e) { log(`    Haiku error: ${e.message}`); continue; }
    if (!replyData) { log(`    Haiku gen failed`); continue; }
    log(`    generated [${replyData.pattern}]: "${replyData.reply}"`);

    // Post via post-comment.js (target = the incoming reply's URL)
    try {
      const textB64 = Buffer.from(replyData.reply, "utf8").toString("base64");
      const out = execSync(`/usr/local/bin/node ${POST_COMMENT_SCRIPT} "${textB64}" "${r.reply_url}" 2>&1`, { encoding: "utf8", maxBuffer: 8*1024*1024 });
      const result = JSON.parse(out.trim().split("\n").pop());
      if (result.ok) {
        log(`    ✅ posted: ${result.url}`);
        postedCount++;
        state.auto_replies.push({
          incoming_reply_id: r.reply_id,
          incoming_reply_author: r.author,
          to_post_id: r.to_post_id,
          auto_reply_url: result.url,
          auto_reply_text: replyData.reply,
          pattern: replyData.pattern,
          posted_at: new Date().toISOString(),
        });
        state.replied_authors_24h[r.author] = new Date().toISOString();
        autoReplyResults.push({ ok: true, to: r.author, text: replyData.reply, url: result.url, pattern: replyData.pattern });

        // 2026-05-18 Tier C: incoming reply 投稿者を follow 候補化 (高品質 engagement 信号)
        // follow-handle.js 経由、既 follow なら skip される、失敗してもメイン flow 続行
        try {
          const followOut = execSync(`/usr/local/bin/node /Users/ny/.openclaw/workspace/scripts/follow-handle.js ${r.author} 2>&1`, { encoding: "utf8", timeout: 240000, maxBuffer: 2*1024*102
```

## プロンプト（反応・分類を決める文）
```
- 一人称「アタシ」固定 (「私」「あたし」「わたし」禁止)
- 「アスカ」「エヴァ」等他作品参照禁止 (IP セーフティ)
- 15-40字程度の短い返信、X 280-weight 内
- 攻撃的・上から目線NG、ハッカー子のドヤ顔は保ちつつ親しみやすく
- ハッシュタグ、URL 一切付けない
- @mention 付けない (X が自動で thread にする)

【返信パターン (Web取材で実証済 high-engagement)】
- 価値追加型 ("そうなのよ、{追加情報}も実は重要よ")
- 共感型 ("わかる、アタシも{経験}したわ")
- 質問返し型 ("ね、{相手の話}気になるけど、{質問}?")
- 肯定+補足型 ("いい目してるじゃない、{補足}")
- 反応型 (内容に応じた素直な反応 "助かるわ" "本当それ" 等)

【避ける】
- 「ありがとう!」だけの薄い返信
- 「いつもありがとうございます」型 (人間味なし)
- 自分の宣伝 (アタシのブログ見て等)
- 短すぎる ("はい", "なるほど")

出力フォーマット (JSON のみ):
{
  "reply": "返信文",
  "pattern": "価値追加|共感|質問返し|肯定補足|反応",
  "reason": "1行"
}`;

async function generateAutoReply(originalPostText, incomingReply) {
  const userMsg = `## 自分の post (元 tweet)
${originalPostText}

## 相手 (@${incomingReply.author}) から来た reply
${incomingReply.text}

このreplyに対して、ハッカー子口調で短く返信を書いて。JSON で返答。`;

  const resp = await ant.call({
    model: HAIKU_MODEL,
    system: AUTO_REPLY_SYSTEM,
    user: userMsg,
    max_tokens: 200,
    temperature: 0.7,
  });
```
