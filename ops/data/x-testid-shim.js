// x-testid-shim.js（2026-12-12）— 新しい X の画面（data-testid が消え、article が role="none"）に、旧い data-testid を「後付け」する。
// 12/10 から、フォロー中の一覧が 0 件・フォロワー取得 0 件・コメント候補なしで、フォロー・解除・返信が止まった（x674・x678）。
// 旧い部品名を探す 125 本のスクリプトを書き換えずに動かすため、Mac の playwright-core の newPage から、この文を毎回ページに差し込む（x681）。
// 新しい作りは x678 で実物を読んだ: ユーザー行 = div[role=link][data-href="/handle"]・投稿 = article[role=none]・本文 = span[id$=-text]・投稿者 = [id$=-author]・操作 = [data-engagement-action] の中の button（aria-pressed）。
(() => {
  if (window.__xshim) return; window.__xshim = 1;
  const T = (el, v) => { if (el && el.getAttribute && !el.getAttribute('data-testid')) el.setAttribute('data-testid', v); };
  const run = () => { try {
    T(document.querySelector('main'), 'primaryColumn');
    document.querySelectorAll('article').forEach((a) => {
      T(a, 'tweet');
      const tx = a.querySelector('span[id$="-text"]'); if (tx) T(tx.closest('div[dir="auto"]') || tx.parentElement, 'tweetText');
      T(a.querySelector('[id$="-author"]'), 'User-Name');
      T(a.querySelector('[id$="-social"]'), 'socialContext');
      const act = (n) => a.querySelector('[data-engagement-action="' + n + '"] button');
      T(act('reply'), 'reply');
      const lk = act('like'); if (lk) lk.setAttribute('data-testid', lk.getAttribute('aria-pressed') === 'true' ? 'unlike' : 'like');
      const rt = act('retweet'); if (rt) rt.setAttribute('data-testid', rt.getAttribute('aria-pressed') === 'true' ? 'unretweet' : 'retweet');
    });
    /* x696: 新しい画面の投稿には <time datetime> が無い（投稿時刻が相対表示だけ）。旧スクリプトの投稿時刻の読み取り用に、
       投稿の番号（スノーフレーク）から時刻を割り出して、見えない <time> を足す */
    document.querySelectorAll('article').forEach((a) => {
      if (a.querySelector('time')) return;
      const l = a.querySelector('a[href*="/status/"]'); const m = l && (l.getAttribute('href') || '').match(/\/status\/(\d+)/);
      if (!m) return;
      try { const ms = Number(BigInt(m[1]) >> 22n) + 1288834974657; const t = document.createElement('time'); t.setAttribute('datetime', new Date(ms).toISOString()); t.style.display = 'none'; a.appendChild(t); } catch (_) {}
    });
    document.querySelectorAll('div[role="link"][data-href]').forEach((row) => {
      if (!/^\/[A-Za-z0-9_]{1,15}$/.test(row.getAttribute('data-href') || '')) return;
      T(row, 'UserCell');
      row.querySelectorAll('button').forEach((b) => { const t = (b.innerText || '').trim();
        if (/^(フォロー中|Following)$/.test(t)) b.setAttribute('data-testid', 'x-unfollow');
        else if (/^(フォローする|フォローバック|Follow|Follow back)$/.test(t)) b.setAttribute('data-testid', 'x-follow'); });
      const ind = Array.from(row.querySelectorAll('div,span')).find((e) => e.children.length === 0 && /^(フォローされています|Follows you)$/.test((e.textContent || '').trim())); T(ind, 'userFollowIndicator');
    });
    /* x686: プロフィールページ（/ハンドル）。「フォロー中」ボタン（aria-label=「@xさんのフォローを解除」）に *-unfollow、「フォローする」に *-follow を付け、
       ページが読めた印（UserName）を、そのボタンの親に付ける（旧スクリプトの waitForSelector 用） */
    if (/^\/[A-Za-z0-9_]{1,15}$/.test(location.pathname)) {
      const main = document.querySelector('main') || document;
      const u = main.querySelector('button[aria-label$="さんのフォローを解除"],button[aria-label^="Unfollow @"]');
      const f = main.querySelector('button[aria-label$="さんをフォロー"],button[aria-label^="Follow @"]');
      if (u) { u.setAttribute('data-testid', '0-unfollow'); T(u.parentElement, 'UserName'); }
      if (f && !u) { f.setAttribute('data-testid', '0-follow'); T(f.parentElement, 'UserName'); }
    }
    document.querySelectorAll('[role="dialog"] button,[role="alertdialog"] button').forEach((b) => { const t = (b.innerText || '').trim();
      if (/^(フォロー解除|Unfollow)$/.test(t)) b.setAttribute('data-testid', 'confirmationSheetConfirm');
      else if (/^(キャンセル|Cancel)$/.test(t)) b.setAttribute('data-testid', 'confirmationSheetCancel'); });
  } catch (_) {} };
  setInterval(run, 400); document.addEventListener('DOMContentLoaded', run); run();
})();
