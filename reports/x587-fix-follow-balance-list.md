# follow-balance の一覧の拾い方を直す（2026-12-05 21:16 JST・$0）

## 1. 直す前の一覧
```
at 2026-12-05T11:39:03.600Z following 684 followers 852
```

## 2. 置き換え
```
バックアップ: .openclaw/workspace/scripts/follow-balance.js.bak-x587
[eval]:10
 "// x587: おすすめ（まだフォローしていない人）が一覧に混ざる。フォロー中ボタン（-unfollow）がある欄だけ拾う。ボタンが 1 つも読めなければ従来どおり全部拾う\n      const cellsAll = Array.from(document.querySelectorAll(\"[data-testid=UserCell]\"));\n      const withBtn = cellsAll.filter((c) => c.querySelector([data-testid$="-follow"],[data-testid$="-unfollow"]));\n      const useF = onlyF && withBtn.length > 0;\n      const cellsUse = useF ? cellsAll.filter((c) => c.querySelector([data-testid$="-unfollow"])) : cellsAll;\n      const all = [];\n      for (const c of cellsUse) for (const el of Array.from(c.querySelectorAll(\"a[href^=\\\"/\\\"]\"))) all.push(el);"],
                                                                                                                                                                                                                                                                         ^^^^^^^^^^^^^^^^^^
Expected ',', got 'string literal'

SyntaxError: Unexpected string
    at makeContextifyScript (node:internal/vm:194:14)
    at compileScript (node:internal/process/execution:420:10)
    at evalTypeScript (node:internal/process/execution:292:22)
    at node:internal/main/eval_string:71:3

Node.js v26.0.0
置き換えに失敗（1）。元のまま。止まる
```
