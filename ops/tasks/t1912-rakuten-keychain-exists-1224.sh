#!/bin/bash
# **楽天ウェブサービスの登録済みの鍵が Mac のキーチェーンにあるかだけを確かめる（t1912・読むだけ・$0）。**
# 鍵の中身は読まない・出さない（security の -w / -g を使わない）。「ある／ない」だけをレポートに書く。
# 2026-12-24 利用者「登録済みの鍵があるかを、Mac のキーチェーンの名前だけ読んで確かめる」。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり。LLM 不使用）
set -uo pipefail
TID="t1912"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-rakuten-keychain-exists-1224.md"
mkdir -p "$RDIR"
{ echo "# 楽天ウェブサービスの鍵の有無（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; echo "中身は読んでいない（有無だけ）。"; echo; } > "$OUT"
for ACC in applicationId accessKey; do
  if security find-generic-password -s "dailyhack-rakuten-ws" -a "$ACC" >/dev/null 2>&1; then
    echo "- \`dailyhack-rakuten-ws\` / \`$ACC\`: **ある**" >> "$OUT"
  else
    echo "- \`dailyhack-rakuten-ws\` / \`$ACC\`: **ない**" >> "$OUT"
  fi
done
cat "$OUT"
exit 0
