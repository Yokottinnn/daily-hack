# おせち2027のスレッド（2026-12-08 18:47 JST・読むだけ・$0）

## 1. キューの中身（id: x-blog-20261208-osechi-2027）
```
{
 "id": "x-blog-20261208-osechi-2027",
 "status": "awaiting_approval",
 "kind": "thread",
 "last_result": {
  "ok": false,
  "step": "thread-reply-1-exec",
  "error": "Command failed: /usr/local/bin/node scripts/post-comment.js \"5Ya36JS144Go5Ya35YeN44Gu6Kej5YeN5pmC6ZaT44Gu6YGV44GE44Go44CBMzHml6Xjgavpo5/jgbnjgZ/jgYTkurrjga7pgbjjgbPmlrnjga/oqJjkuovjgavnva7jgYTjgZ/jgo/jgIIKCmh0dHBzOi8vZGFpbHktaGFjay5maWVsZGJlc2lkZS5jb20vcG9zdHMvb3NlY2hpLTIwMjctcmVpem91LXJlaXRvdS8=\" \""
 },
 "chain": [
  {
   "role": "hook",
   "x_tweet_id": null,
   "text_head": "おせち2027、売れ筋は8品よ。\n\n・板前魂「飛翔」\n・ベルーナ「希」\n・博多久松「博多」\n・田中屋監修「彩幸」\n・中村",
   "text_len": 147,
   "has_url": false,
   "images": 9
  },
  {
   "role": "cta",
   "x_tweet_id": null,
   "text_head": "冷蔵と冷凍の解凍時間の違いと、31日に食べたい人の選び方は記事に置いたわ。\n\nhttps://daily-hack.fi",
   "text_len": 106,
   "has_url": true,
   "images": 0
  }
 ]
}
```

## 2. 実行ログ（publish-osechi-2027-oneshot.log）の末尾 40 行
```
[2026-12-08 11:52:02] start
[run-publish] thread_chain mode
[post-via-playwright] attached 9/9 image(s)
[post-via-playwright] alt set for image 1 (350 chars)
[post-via-playwright] alt set for image 2 (135 chars)
[post-via-playwright] alt set for image 3 (154 chars)
[post-via-playwright] alt set for image 4 (124 chars)
[post-via-playwright] alt set for image 5 (131 chars)
[post-via-playwright] alt set for image 6 (147 chars)
[post-via-playwright] alt set for image 7 (140 chars)
{"ok":false,"step":"thread-main-exec","error":"Command failed: /usr/local/bin/node scripts/post-via-playwright.js \"44GK44Gb44GhMjAyN+OAgeWjsuOCjOeti+OBrzjlk4HjgojjgIIKCuODu+adv+WJjemtguOAjOmjm+e/lOOAjQrjg7vjg5njg6vjg7zjg4rjgIzluIzjgI0K44O75Y2a5aSa5LmF5p2+44CM
[wb] t1=null t2=null ok=false
[2026-12-08 11:54:10] 出ていない。60 秒後に 1 回だけ出し直す（x521 と同じ）
[run-publish] thread_chain mode
[post-via-playwright] attached 9/9 image(s)
[post-via-playwright] alt set for image 1 (350 chars)
[post-via-playwright] alt set for image 2 (135 chars)
[post-via-playwright] alt set for image 3 (154 chars)
[post-via-playwright] alt set for image 4 (124 chars)
[post-via-playwright] alt set for image 5 (131 chars)
[post-via-playwright] alt set for image 6 (147 chars)
[post-via-playwright] alt set for image 7 (140 chars)
[post-via-playwright] alt set for image 8 (162 chars)
[post-via-playwright] alt set for image 9 (128 chars)
[x-action-pacer] tweet: 空いた
[step] connect t=0ms
[step] navigate-target t=3435ms
[step] find-reply-textarea t=9610ms
[textarea] found via primary sel: div[data-testid^="tweetTextarea_"][contenteditable="true"] t=9666ms
[step] type-text t=9667ms
[x154] article が無い。いいねは飛ばす
{"ok":false,"step":"thread-reply-1-exec","error":"Command failed: /usr/local/bin/node scripts/post-comment.js \"5Ya36JS144Go5Ya35YeN44Gu6Kej5YeN5pmC6ZaT44Gu6YGV44GE44Go44CBMzHml6Xjgavpo5/jgbnjgZ/jgYTkurrjga7pgbjjgbPmlrnjga/oqJjkuovjgavnva7jgYTjgZ/jgo/jgIIKCmh0
[wb] t1=null t2=null ok=false
[2026-12-08 11:57:43] done rc=0
```

## 3. run-publish.sh のスレッドの出し方（2 通目のところ）
```
2:# run-publish.sh (v3.2 2026-05-15: thread_chain サポート)
3:# 既存機能: text + image + thread_url_text の自動 reply
4:# 新規: kind=thread / thread_chain[] → main + 各 reply を順次投稿
7:#   - thread_chain[]: [{text, role: hook|link|body|cta, image_path?, url?}]
9:#   - 2個目以降 = reply chain (post-comment.js with previous tweet URL as target)
21:  thread_url_text: e.thread_url_text || null,
22:  thread_chain: e.thread_chain || null,
35:  process.stdout.write((o.thread_chain && Array.isArray(o.thread_chain) && o.thread_chain.length > 1) ? 'yes' : 'no');
78:# === Branch 1: thread_chain mode ===
80:  echo "[run-publish] thread_chain mode" >&2
87:const chain = o.thread_chain;
93:  for (let i = 0; i < chain.length; i++) {
94:    const item = chain[i];
110:        results.push({ index: i, role: item.role || 'main', ...r });
112:        else { console.log(JSON.stringify({ ok: false, step: 'thread-main', error: r.error || 'main post failed', thread_results: results })); return; }
114:        console.log(JSON.stringify({ ok: false, step: 'thread-main-exec', error: e.message, child_stdout: String(e.stdout || '').slice(-700), child_stderr: String(e.stderr || '').slice(-700), thre
119:      if (!prevUrl) { console.log(JSON.stringify({ ok: false, step: 'thread-reply', error: 'no prev url for reply ' + i, thread_results: results })); return; }
127:        results.push({ index: i, role: item.role || 'reply', ...r });
129:        else { console.log(JSON.stringify({ ok: false, step: 'thread-reply-' + i, error: r.error || 'reply ' + i + ' failed', thread_results: results })); return; }
131:        console.log(JSON.stringify({ ok: false, step: 'thread-reply-' + i + '-exec', error: e.message, child_stdout: String(e.stdout || '').slice(-700), child_stderr: String(e.stderr || '').slice(
```
