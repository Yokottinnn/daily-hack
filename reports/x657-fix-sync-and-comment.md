# 目印付けの aria-disabled 固定を直す（2026-12-12 15:56:44 JST）

```
post-via-playwright.js: sync 修正 1 件
post-comment.js: sync 修正 0 件
post-comment.js: 初期スクリプトを追加（ctx）
```

## 構文チェック
```
post-via-playwright: OK
post-comment: OK
```
## DRYRUN（2 枚＋ALT・投稿しない）
```
[post-via-playwright] attached 2/2 image(s)
[post-via-playwright] alt set for image 1 (18 chars)
[post-via-playwright] alt set for image 2 (18 chars)
{"ok":true,"dry":true,"state":{"post":true,"dis":false,"removes":2,"ta":12}}
```
投稿していない（X_DRYRUN）。LLM 不使用・$0。
