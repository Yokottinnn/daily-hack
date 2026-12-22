# 書き戻しの食い違い（2026-12-22 18:52:55 JST・読むだけ）

## 書き戻しスクリプト
```
-rw-r--r--  1 ny  staff  1045 Dec 21 18:55 /Users/ny/.openclaw/workspace/scripts/.publish-artists-2027-writeback.js
const fs=require("fs");const [qp,id]=process.argv.slice(2);let raw="";
process.stdin.on("data",d=>raw+=d).on("end",()=>{const q=JSON.parse(fs.readFileSync(qp,"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts);
const e=rows.find(x=>x&&x.id===id);if(!e){console.log("[wb] entry なし");return;}e.auto_publish=false;
const line=raw.split(/\r?\n/).filter(l=>l.trim().startsWith("{")).pop();let r=null;try{r=JSON.parse(line)}catch(_){}
const t1=r&&(r.tweet_id||null);const rs=(r&&r.thread_results)||[];const t2=(rs[1]&&(rs[1].reply_tweet_id||rs[1].tweet_id))||null;
if(t1){e.status="posted";e.x_tweet_id=t1;e.posted_at=new Date().toISOString();if(e.thread_chain&&e.thread_chain[0])e.thread_chain[0].x_tweet_id=t1;if(e.thread_chain&&e.thread_chain[1]&&t2)e.thread_cha
e.last_result=r?{ok:!!r.ok,step:r.step||null,error:(r.error||"").slice(0,300)}:{ok:false,step:"no-json"};
fs.writeFileSync(qp+".tmp",JSON.stringify(q,null,2));fs.renameSync(qp+".tmp",qp);console.log("[wb] t1="+t1+" t2="+t2+" ok="+(r&&r.ok));});
```

## キューの行（artists・本文を除く）と更新時刻
```
-rw-r--r--  1 ny  staff  2083320 Dec 22 18:30 /Users/ny/.openclaw/workspace/data/post_queue.json
{"id":"x-news-20261219-artists-2027","kind":"thread","status":"superseded","auto_publish":false,"scheduled_at":"2026-12-19T03:09:00.000Z","created_at":"2026-12-13T14:45:34.637Z","image_path":"/Users/ny/.openclaw/workspace/data/x-xc-news-artists-2027/1-collage.jpg,/Users/ny/.openclaw/workspace/data/x-xc-news-artists-2027/2-list.jpg","_note":"2026-12-13 利用者「このドラフトは投稿してしまって大丈夫なので、19日土曜日に投稿予約して」。12/19 12:09 の 1 回だけのジョブ（com.dailyhack.publish-artists-2027-oneshot）が run-publish.sh で出す。文面は指示なく変えない","last_result":{"ok":false,"step":"thread-main-exec","error":"Command failed: /usr/local/bin/node scripts
{"id":"x-news-20261222-artists-2027","kind":"thread","status":"awaiting_approval","auto_publish":false,"scheduled_at":"2026-12-22T03:11:00.000Z","created_at":"2026-12-21T09:55:35.679Z","image_path":"/Users/ny/.openclaw/workspace/data/x-xc-news-artists-2027/1-collage.jpg,/Users/ny/.openclaw/workspace/data/x-xc-news-artists-2027/2-list.jpg","_note":"2026-12-13 利用者「このドラフトは投稿してしまって大丈夫なので、19日土曜日に投稿予約して」。12/19 12:09 の 1 回だけのジョブ（com.dailyhack.publish-artists-2027-r2-oneshot）が run-publish.sh で出す。文面は指示なく変えない","last_result":{"ok":false,"step":"thread-main-exec","error":"Command failed: /usr/local/bin/no
```

## 書き戻しのログ行
```
[wb] t1=null t2=null ok=false
[wb] t1=2135212289485840678 t2=2135212418448167029 ok=true
```
