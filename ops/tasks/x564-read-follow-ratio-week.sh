#!/bin/bash
# x564（2026-11-30・読むだけ・$0）: 毎週のフォロー比率チェック。11/30 朝のヘッダーで 581/765＝0.759。警戒線（0.639）を 4 週続けて超え、前週 0.731 から上がった。日ごとの外した件数・フォローした件数を読む。
# この 1 週間に、フォローした件数・外した件数を日ごとに数え、follow-balance が外せなかった理由を読む。毎朝の数字の更新も見る。
# **何も書き換えない・押さない。** 他人のハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"
OUT="${OPS_REPORT_DIR:-/tmp}/x564-follow-ratio-week.md"
hide() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s#(x|twitter)\.com/(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}#$1.com/<伏せ>#g'; }
{
echo "# フォロー比率の 1 週間（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 外した件数（follow-balance・日ごと・JST の日付ではなくログの日付）"; echo '```'
F="$L/follow-balance.log"
for d in 2026-11-23 2026-11-24 2026-11-25 2026-11-26 2026-11-27 2026-11-28 2026-11-29; do
  s="$(grep -c "^\[$d.*start" "$F" 2>/dev/null | head -1)"; u="$(grep "^\[$d" "$F" 2>/dev/null | awk '!seen[$0]++' | grep -c '外れた' | head -1)"
  printf '%s  起動 %s 回 ／ 外れた %s 件\n' "$d" "${s:-0}" "${u:-0}"
done
echo "--- 直近の回の終わり"
tail -n 25 "$F" 2>/dev/null | cut -c1-200 | hide
echo '```'
echo; echo "## フォローした件数（ログに出る件数・日ごと）"; echo '```'
for f in "$L"/*follow*.log; do
  case "$f" in *follow-balance*|*unfollow*) continue;; esac
  [ -f "$f" ] || continue
  echo "[$(basename "$f")]"
  for d in 2026-11-23 2026-11-24 2026-11-25 2026-11-26 2026-11-27 2026-11-28 2026-11-29; do
    n="$(grep "$d" "$f" 2>/dev/null | grep -ciE 'followed|フォローした|✓ follow|follow ok' | head -1)"
    [ "${n:-0}" != "0" ] && printf '  %s  %s 件\n' "$d" "$n"
  done
done
echo '```'
echo; echo "## 載っているフォロー系のジョブ"; echo '```'
for lb in ai.openclaw.follow-balance ai.openclaw.mutual-prune ai.openclaw.badge-followback ai.openclaw.competitor-follower-follow ai.openclaw.hashtag-follow; do
  printf '%-44s ' "$lb"; launchctl print "gui/$(id -u)/$lb" 2>/dev/null | grep -E '^\s*(state|runs|last exit code) =' | tr -s ' \n' ' ' || true; echo
done
echo '```'
echo; echo "## 毎朝の数字（x-numbers）の更新"; echo '```'
ls -la "$W/data"/x-numbers*.json "$L"/*x-numbers*.log 2>/dev/null | sed "s#$HOME#~#"
for f in "$L"/*x-numbers*.log "$L"/*board-numbers*.log; do [ -f "$f" ] && { echo "--- $(basename "$f")"; tail -n 8 "$f" | cut -c1-200 | hide; }; done
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"
exit 0
