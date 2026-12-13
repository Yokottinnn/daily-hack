# work-window.js（2026-12-13 21:59:27 JST・読むだけ）

```
     117 /Users/ny/.openclaw/workspace/scripts/lib/work-window.js
"use strict";
/**
 * work-window.js — 自動化専用ウィンドウを作り、そこだけで作業する。
 *
 * 2026-08-09: Jordan の作業ウィンドウ（Gmail / Drive / freee / A8 等 17枚）に
 * 勝手にタブを開き、bringToFront で画面まで奪う事故を繰り返した。
 *
 * 設計の要点:
 *   1. 保護ウィンドウ一覧 (data/protected-windows.json) を持ち、そこには絶対に触れない
 *   2. 自動化は必ず **新規ウィンドウ** を作る。newWindow:false は使わない
 *      （Chrome は "最後にアクティブなウィンドウ" にタブを作るため、Jordan の画面に生える）
 *   3. タブを掴む前後で windowId を検証し、保護ウィンドウなら即座に閉じて例外を投げる
 *   4. bringToFront は呼ばない（画面を奪わない）
 */
const fs = require("fs");

const CDP = process.env.CHROME_CDP_URL || "http://127.0.0.1:18810";
const PROTECTED = "/Users/ny/.openclaw/workspace/data/protected-windows.json";
const STATE = "/Users/ny/.openclaw/workspace/data/automation-window.json";

function protectedWindows() {
  try { return JSON.parse(fs.readFileSync(PROTECTED, "utf8")).protected || []; }
  catch { return []; }
}
function loadState() { try { return JSON.parse(fs.readFileSync(STATE, "utf8")); } catch { return {}; } }
function saveState(s) { try { fs.writeFileSync(STATE, JSON.stringify(s, null, 2)); } catch {} }

async function windowIdOf(session, targetId) {
  try { return (await session.send("Browser.getWindowForTarget", { targetId })).windowId; }
  catch { return null; }
}

/**
 * 自動化専用ウィンドウに新しいタブを開く。
 * @param {string} task 作業名（"x-post" / "x-follow" / "blog" 等）
 */
async function openWorkTab(task, opts = {}) {
  if (!task || typeof task !== "string") {
    throw new Error("openWorkTab: task 名は必須");
  }
  const { chromium } = require("playwright-core");
  const browser = await chromium.connectOverCDP(opts.cdp || CDP, { timeout: opts.timeout || 20000 });
  const context = browser.contexts()[0];
  const session = await browser.newBrowserCDPSession();
  const guarded = protectedWindows();

  // 自動化ウィンドウが生きているか確認
  const state = loadState();
  let ourWindowId = state.windowId || null;
  if (ourWindowId != null) {
    // 保護ウィンドウを自動化用として記録してしまっていたら破棄（安全側）
    if (guarded.includes(ourWindowId)) ourWindowId = null;
    else {
      try { await session.send("Browser.getWindowBounds", { windowId: ourWindowId }); }
      catch { ourWindowId = null; }
    }
  }

  // 一意の目印。Jordan の空タブを誤って掴まないため。
  const marker = `openclaw-${task}-${Date.now()}-${Math.floor(Math.random() * 1e6)}`;

  // **常に新規ウィンドウを作る。** newWindow:false は Jordan の画面にタブを生やすので使わない。
  // 既存の自動化ウィンドウがある場合も、そこへ確実に入れる手段が CDP に無いため新規で作る。
  const created = await session.send("Target.createTarget", {
    url: `about:blank#${marker}`,
    newWindow: true,
    background: true,          // 画面を前面に出さない
  });
  const targetId = created.targetId;
  const wid = await windowIdOf(session, targetId);

  // ---- 保護ウィンドウに入ってしまったら即撤退 ----
  if (wid == null || guarded.includes(wid)) {
    try { await session.send("Target.closeTarget", { targetId }); } catch {}
    try { await browser.close(); } catch {}
    throw new Error(`openWorkTab: 保護ウィンドウ(${wid})にタブが作られたため中止・削除しました`);
  }
  ourWindowId = wid;
  saveState({ windowId: ourWindowId, task, createdAt: new Date().toISOString() });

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

## shim を入れる口（browserContext.js）
```
1
254:    { const __xp = import_page.Page.from((await this._channel.newPage()).page); /* x681-shim */ try { const __xs = r
```
