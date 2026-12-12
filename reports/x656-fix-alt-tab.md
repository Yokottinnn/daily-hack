# 送信前の「ポスト」が押せない原因を読む（2026-12-12 15:41:22 JST）

```
診断の出力を追加
構文 OK
```

## DRYRUN（2 枚＋ALT・投稿しない）
```
[post-via-playwright] attached 2/2 image(s)
[post-via-playwright] alt set for image 1 (18 chars)
[post-via-playwright] alt set for image 2 (18 chars)
[dbg-x656] {"dialogs":1,"ta":["いまどうしてる?:0","いまどうしてる?:12"],"btns":[{"tid":null,"dis":true,"ad":null,"inDlg":false},{"tid":"tweetButton","dis":false,"ad":"true","inDlg":true}]}
{"ok":false,"step":"verify-submittable","error":"X refused to enable the post button — nothing was posted","reason":"post_button_disabled","weighted_length":12,"image_attached":true}
```
投稿していない（X_DRYRUN）。LLM 不使用・$0。
