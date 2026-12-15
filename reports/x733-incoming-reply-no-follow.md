# 返信相手のフォローを止めて再開（2026-12-15 22:54:06 JST）
```
書き換え案を作った
書き換えた。元は /Users/ny/.openclaw/workspace/scripts/incoming-reply-watcher.js.bak-x733
178:    // x732-no-ads: 広告・営業・勧誘の語や URL を含む返信は返さない（2026-12-14 に広告ア�
179:    if (/キャンペーン|広告|出稿|特典|プレゼント企画|フォロー&?RT|抽選で|副業|稼げ|稼�
195:    if (replyData.pattern === "無視" || !String(replyData.reply || "").trim() || /場違い|関係ない|関係な
219:        /* x733-no-follow: 返信相手を自動でフォローしない（INCOMING_REPLY_FOLLOW=1 のときだけ�
```

## 再開
```
plist を戻した
bootstrap rc=0 
→ **載っている**
	path = /Users/ny/Library/LaunchAgents/ai.openclaw.incoming-reply-watcher.plist
	state = not running
	runs = 0
```
