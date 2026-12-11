#!/bin/bash
# x645（2026-12-11）: ai.openclaw.hashtag-follow を止める（利用者がダイアログで選んだ。10 日間 成功 0 件）。plist を .disabled にリネームして bootout。一覧は消さない（CLAUDE.md の決まり）。結果は launchctl print で確かめる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x645-disable-hashtag-follow.md"; mkdir -p "$RDIR"
L="ai.openclaw.hashtag-follow"; P="$HOME/Library/LaunchAgents/$L.plist"
{ echo "# hashtag-follow を止める（$(date '+%F %T') JST）"; echo '```'
launchctl bootout "gui/$(id -u)/$L" 2>&1 | head -2
[ -f "$P" ] && mv "$P" "$P.disabled" && echo "リネーム: $P.disabled"
ls "$HOME/Library/LaunchAgents" | grep -i hashtag
echo "--- print（載っていなければ Could not find が出る）"; launchctl print "gui/$(id -u)/$L" 2>&1 | head -3
echo '```'; } > "$OUT" 2>&1
cat "$OUT"; exit 0
