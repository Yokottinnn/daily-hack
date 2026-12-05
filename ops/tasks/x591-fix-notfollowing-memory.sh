#!/bin/bash
# x591（2026-12-05）: 利用者「フォロー解除が効かない原因を直す」。費用 $0・LLM 不使用。
# 原因（x590 で確定）: follow-balance が『フォローしていない』と覚えている人（496 件）を、プロフィールで開き直すと実際はフォロー中だった（9 件中 9 件）。
#   解除の直前に「フォロー中ボタンが無い」と一度で決めてしまい（描画前・おすすめの『フォロー』ボタンだけ見えた）、その人を『未フォロー』として覚え、以後ずっと候補から外していた。
#   覚えた 496 件のうち 94 件は今もフォロー中の一覧に居る。本当に外せる人が候補に残らず、12/5 は 0 件・ほかの日も 1〜7 件だった。
# 直し: ①覚えを空にする（バックアップを残す）②「無い」と決める前に、開き直してもう一度だけ待つ ③follow-balance を 1 回走らせる（launchctl kickstart。解除は通常の上限・間隔で）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; F="$W/scripts/follow-balance.js"; NF="$W/data/follow-balance-notfollowing.json"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x591-fix-notfollowing-memory.md"
{
echo "# 『未フォロー』の覚えを直す（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
echo; echo "## 1. 覚えを空にする"; echo '```'
if [ -f "$NF" ]; then
  n="$("$NODE_BIN" -e 'console.log(JSON.parse(require("fs").readFileSync(process.argv[1],"utf8")).length)' "$NF" 2>/dev/null)"
  cp -p "$NF" "$NF.bak-x591" && echo "バックアップ: ${NF#$HOME/}.bak-x591（$n 件）"
  printf '[]\n' > "$NF" && echo "空にした"
else echo "覚えのファイルが無い"; fi
echo '```'
echo; echo "## 2. 『無い』と決める前にもう一度待つ"; echo '```'
if grep -q 'x591: 一度で' "$F"; then echo "もう直してある（x591）"; else
cp -p "$F" "$F.bak-x591"
PATCH="$W/scripts/.x591-patch.js"
cat > "$PATCH" <<'PJS'
const fs = require("fs"); const p = process.argv[2]; const s = fs.readFileSync(p, "utf8");
const anchor = String.raw`      if (!btn) {
        // **「無い」と決める前に、なぜ無いのかを出す。**`;
const n = s.split(anchor).length - 1;
if (n !== 1) { console.log("FAIL 一致が " + n + " 件"); process.exit(3); }
const add = String.raw`      // x591: 一度で「無い」と決めない。開き直して、もう一度だけ待つ（x590: 『フォローしていない』と覚えた人は、開き直すと実際はフォロー中だった）
      if (!btn) {
        await page.reload({ waitUntil: "domcontentloaded", timeout: 30000 }).catch(() => {});
        await page.waitForTimeout(3000);
        for (let w = 0; w < 15; w++) {
          btn = await findBtn();
          if (btn) break;
          await page.waitForTimeout(1000);
        }
      }
`;
fs.writeFileSync(p + ".x591tmp", s.replace(anchor, () => add + anchor));
console.log("OK 置き換えを書いた（一時ファイル）");
PJS
"$NODE_BIN" "$PATCH" "$F" 2>&1; RC=$?; rm -f "$PATCH"
if [ "$RC" -ne 0 ]; then echo "置き換えに失敗（$RC）。元のまま"; else
  cp "$F.x591tmp" "$W/scripts/.x591-check.js" && "$NODE_BIN" --check "$W/scripts/.x591-check.js" 2>&1 | head -4; CRC=${PIPESTATUS[0]}; rm -f "$W/scripts/.x591-check.js"
  if [ "$CRC" -ne 0 ]; then echo "構文エラー。元のまま"; rm -f "$F.x591tmp"; else mv "$F.x591tmp" "$F" && echo "置き換えた（構文 OK）"; fi
fi
fi
echo '```'
echo; echo "## 3. follow-balance を 1 回走らせる"; echo '```'
launchctl kickstart "gui/$(id -u)/ai.openclaw.follow-balance" 2>&1 | head -2; echo "kickstart rc=${PIPESTATUS[0]}"
echo '```'
echo; echo "## 戻すとき"; echo '```bash'
echo "cp -p \"$NF.bak-x591\" \"$NF\"; cp -p \"$F.bak-x591\" \"$F\""
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
