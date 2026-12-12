# 投稿・返信スクリプトを新しい画面に合わせる（2026-12-12 13:16:38 JST）

```
post-via-playwright.js: selector 置換 2 件 / 初期スクリプト 追加
ALT ブロックを置換
添付をファイル選択経由に
DRYRUN を追加
post-comment.js: selector 置換 4 件 / 初期スクリプト newPage が見つからず追加せず
```

## 構文チェック
```
post-via-playwright: OK
post-comment: OK
```
## DRYRUN（2 枚＋ALT・投稿しない）
```
[post-via-playwright] attached 2/2 image(s)
{"ok":false,"step":"alt-text","error":"locator.fill: Timeout 30000ms exceeded.\nCall log:\n  - waiting for locator('[role=\"dialog\"]').last().locator('textarea').first()\n    - locator resolved to <textarea rows=\"3\" id=\"_r_v7_\" aria-label=\"詳細\" maxlength=\"1000\" placeholder=\"詳細\" class=\"rounded-sm border px-4 py-3 text-body text-primary transition-[color,border-color,box-shadow,background-color] duration-200 ease-out max-sm:text-[length:max(16px,calc(16/var(--x-root-font-size,16)*1rem))] pointer-coarse:text-[length:max(16px,calc(16/var(--x-root-font-size,16)*1rem))] border-normal bg-transparent hover:border-active field-sizing-content min-h-[calc(var(--textarea-min-lines)*1lh+1.5rem+2px)] w-full res…></textarea>\n    - fill(\"x654 dry-run alt 1\")\n  - attempting fill action\n    2 × waiting for element to be visible, enabled and editable\n      - element is not visible\n    - retrying fill action\n    - waiting 20ms\n    2 × waiting for element to be visible, enabled and editable\n      - element is not visible\n    - retrying fill action\n      - waiting 100ms\n    59 × waiting for element to be visible, enabled and editable\n       - element is not visible\n     - retrying fill action\n       - waiting 500ms\n"}
```
投稿していない（X_DRYRUN）。LLM 不使用・$0。
