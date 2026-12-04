# 8 会場を出し直す（2026-12-05 00:14:27 JST・$0）

## 0. キュー
```
  notposted awaiting_approval
```

## 1. 投稿画面を開いて見る
```
url=https://x.com/compose/post
textarea=true
見えている文字（先頭）: キーボードショートカットを表示するには、はてなマークを押してください。 キーボードショートカットを表示 下書き いまどうしてる？ 全員が返信できます ポストする ホーム 話題を検索 通知 チャット 通話 Grok プレミアム 履歴 記事 プロフィール もっと見る ポスト�
```

## 2. 出す
```
[post-via-playwright] alt set for image 8 (161 chars)
[post-via-playwright] alt set for image 9 (138 chars)
[post-via-playwright] alt set for image 10 (144 chars)
[x-action-pacer] tweet: 空いた
[step] connect t=0ms
[step] navigate-target t=761ms
[step] find-reply-textarea t=6930ms
[textarea] found via primary sel: div[data-testid^="tweetTextarea_"][contenteditable="true"] t=6970ms
[step] type-text t=6970ms
[x154] article が無い。いいねは飛ばす
[step] arm-response-listener t=10422ms
[step] submit t=10424ms
[step] wait-response-or-confirm t=10502ms
[step] wait-textarea-clear t=10877ms
{"ok":true,"tweet_id":"2128871128378888413","url":"https://x.com/heng_ji31590/status/2128871128378888413","thread_count":2,"thread_results":[{"index":0,"role":"hook","ok":true,"tweet_id":"2128871128378888413","url":"https://x.com/heng_ji31590/status/2128871128378888413","image_attached":true,"captured_via":"graphql_response"},{"index":1,"role":"cta","ok":true,"reply_tweet_id":"2128871209089860075"
[wb] t1=2128871128378888413 t2=2128871209089860075 ok=true
  rc=0
```
**LLM 不使用（$0）。**
