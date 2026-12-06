#!/bin/bash
# x599（2026-12-06）: フォローバックしてくれない種類の相手を、こちらからフォローしない（CLAUDE.md 最上位ルール 19・2026-12-05）。費用 $0・LLM 不使用。
# follow-handle.js はフォローの全経路が通る口。ここに ① 企業・公式・球団・メディア・著名人・インフルエンサーを名前と自己紹介から弾く判定 ② 既定値の引き締め（相手のフォロー÷フォロワー 0.7 以上・相手のフォロワー 4,999 人以下・公式名の判定を「記録のみ」から「弾く」へ）を足す。
# 自己紹介に「フォロバ」「相互フォロー」とある人は、公式・法人の強い手がかりが無い限り弾かない。
set -uo pipefail
W="$HOME/.openclaw/workspace"; S="$W/scripts/follow-handle.js"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x599-follow-exclude-nonfollowback.md"
{
echo "# フォローの除外を足す（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
echo '```'
if [ ! -f "$S" ]; then echo "follow-handle.js が無い"; elif grep -q 'x599:' "$S"; then echo "もう入れてある（x599）"; else
cp -p "$S" "$S.bak-x599" && echo "バックアップ: ${S#$HOME/}.bak-x599"
PATCH="$W/scripts/.x599-patch.js"
cat > "$PATCH" <<'PJS'
const fs = require("fs"); const p = process.argv[2]; let s = fs.readFileSync(p, "utf8");
const cnt = (a) => s.split(a).length - 1;
const anchor = String.raw`  // Phase 3: just rely on common filters`;
if (cnt(anchor) !== 1) { console.log("FAIL anchor 一致 " + cnt(anchor)); process.exit(3); }
const add = String.raw`  // x599: フォローバックしてくれない種類（企業・公式・球団・メディア・著名人・インフルエンサー）を、名前と自己紹介から弾く
  {
    const nm = String(profile.display_name || "");
    const b = String(bio || "");
    const ORG_RE = /公式|official|株式会社|有限会社|合同会社|編集部|広報|球団|プロ野球|Ｊリーグ|Jリーグ|Ｂリーグ|Bリーグ|新聞|放送局|報道|メディア|ニュース|カンパニー|Inc\.|Corp\.|Co\.,?\s*Ltd/i;
    const CELEB_RE = /インフルエンサー|YouTuber|ユーチューバー|タレント|アーティスト|俳優|女優|声優|アイドル|芸人|歌手|著書|作家|PR案件|案件(の)?(ご)?依頼|お仕事(の)?(ご)?依頼|取材(の)?(ご)?依頼|総フォロワー|累計フォロワー|登録者\s*[0-9０-９,.万]+/i;
    const wantsBack = /フォロバ|フォローバック|フォロー返し|相互フォロー|相互(で)?フォロー/.test(b);
    const m1 = (nm.match(ORG_RE) || b.match(ORG_RE));
    if (m1) return { ok: false, reason: "x599: 企業・公式・メディア系（" + m1[0] + "）はフォロバが期待できない", phase };
    const m2 = (nm.match(CELEB_RE) || b.match(CELEB_RE));
    if (m2 && !wantsBack) return { ok: false, reason: "x599: 著名人・インフルエンサー系（" + m2[0] + "）はフォロバが期待できない", phase };
  }

  // Phase 3: just rely on common filters`;
s = s.replace(anchor, () => add);
const rep = (a, b) => { if (cnt(a) === 1) { s = s.replace(a, () => b); console.log("OK 既定値: " + a + " → " + b); } else console.log("skip（一致 " + cnt(a) + "）: " + a); };
rep(String.raw`process.env.FOLLOW_MIN_RATIO || "0"`, String.raw`process.env.FOLLOW_MIN_RATIO || "0.7"`);
rep(String.raw`process.env.FOLLOW_MAX_FOLLOWERS || 50000`, String.raw`process.env.FOLLOW_MAX_FOLLOWERS || 4999`);
rep(String.raw`process.env.FOLLOW_NAME_FILTER || "log"`, String.raw`process.env.FOLLOW_NAME_FILTER || "on"`);
fs.writeFileSync(p + ".x599tmp", s);
console.log("OK 置き換えを書いた（一時ファイル）");
PJS
"$NODE_BIN" "$PATCH" "$S" 2>&1; RC=$?; rm -f "$PATCH"
if [ "$RC" -ne 0 ]; then echo "置き換えに失敗（$RC）。元のまま"; else
  cp "$S.x599tmp" "$W/scripts/.x599-check.js" && "$NODE_BIN" --check "$W/scripts/.x599-check.js" 2>&1 | head -4; CRC=${PIPESTATUS[0]}; rm -f "$W/scripts/.x599-check.js"
  if [ "$CRC" -ne 0 ]; then echo "構文エラー。元のまま"; rm -f "$S.x599tmp"; else mv "$S.x599tmp" "$S" && echo "置き換えた（構文 OK）"; fi
fi
fi
echo '```'
echo; echo "## 入れたあとの該当行"; echo '```'
grep -nE 'x599|FOLLOW_MIN_RATIO|FOLLOW_MAX_FOLLOWERS|FOLLOW_NAME_FILTER' "$S" 2>/dev/null | cut -c1-200 | head -14
echo '```'
echo; echo "## 戻すとき"; echo '```bash'; echo "cp -p \"$S.bak-x599\" \"$S\""; echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
