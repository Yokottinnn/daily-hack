# work-window の後半と来日一覧（2026-12-13 22:02:38 JST・読むだけ）

## work-window.js 80〜117 行
```

  // 目印が一致するページだけを採用
  let page = null;
  for (let i = 0; i < 40 && !page; i++) {
    page = context.pages().find(p => (p.url() || "").includes(marker));
    if (!page) await new Promise(r => setTimeout(r, 250));
  }
  if (!page) {
    try { await session.send("Target.closeTarget", { targetId }); } catch {}
    try { await browser.close(); } catch {}
    throw new Error("openWorkTab: 作成タブを特定できず中止（他タブには触れていません）");
  }
  page.on("dialog", d => d.dismiss().catch(() => {}));

  /** 操作前に必ず呼ぶ。保護ウィンドウなら例外。 */
  async function assertSafe() {
    const now = await windowIdOf(session, targetId);
    if (now == null) throw new Error("assertSafe: 自分のタブが消えています");
    if (protectedWindows().includes(now)) {
      throw new Error(`assertSafe: 保護ウィンドウ(${now})を操作しようとしました`);
    }
    return true;
  }

  let closed = false;
  return {
    page, browser, task, windowId: ourWindowId, targetId, assertSafe,
    /** 自分のタブとウィンドウだけ閉じる */
    async close() {
      if (closed) return;
      closed = true;
      try { await session.send("Target.closeTarget", { targetId }); } catch {}
      try { await browser.close(); } catch {}
    },
  };
}

module.exports = { openWorkTab, protectedWindows };
```

## Metropolis: 2027 年に来日する海外アーティスト（一覧記事）
```
URL: https://metropolisjapan.com/international-artists-japan-2027/
```

## Charlie Puth の日本公演（Metropolis など）
```
https://metropolisjapan.com/events/charlie-puth-tokyo/ HTTP=404
https://metropolisjapan.com/events/charlie-puth-japan-tour-2027/ HTTP=404
https://www.timeout.com/tokyo/news/charlie-puth-is-coming-to-japan-in-2027 HTTP=404
```
