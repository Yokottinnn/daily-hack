# post-comment.js を新しい画面に合わせる（2026-12-12 20:24:17 JST）

```
フォーカス確認: 置換
打った文字の照合: 置換
aria-disabled の固定: 置換
DRYRUN を追加
```

```
構文 OK
```
## DRYRUN（自分の投稿のページ・返信は押さない）
```
[x-action-pacer] tweet: 空いた
[step] connect t=0ms
[step] navigate-target t=399ms
[step] find-reply-textarea t=6933ms
[textarea] found via primary sel: div[data-testid^="tweetTextarea_"][contenteditable="true"], [role="dialog"] textarea[aria-label^="いまどうしてる"], textarea[aria-label^="返信をポスト"] t=7002ms
[step] type-text t=7002ms
{"ok":true,"dry":true,"state":{"btn":true,"btnDisabled":false,"ariaDisabled":"false","ta":12}}
```
返信は押していない（X_DRYRUN）。LLM 不使用・$0。
